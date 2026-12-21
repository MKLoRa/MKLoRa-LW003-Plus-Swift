//
//  MKAISwiftInterface+Config.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 多帧指令（过滤的广播名称列表）每一帧的最大字节数
private let maxDataLen = 100

// MARK: - 设备配置接口（对应 OC `MKAIInterface (MKAIConfig)`）

public extension MKAISwiftInterface {

    // MARK: - System

    /// Device shutdown.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_powerOff(sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .powerOff,
                   data: "ed01000000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Restart the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_restartDevice(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .restartDevice,
                   data: "ed01000100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_factoryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .factoryReset,
                   data: "ed01000200",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sync device time.
    /// - Parameters:
    ///   - timestamp: UTC
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDeviceTime(_ timestamp: UInt,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = String(format: "%1lx", timestamp)
        let commandString = "ed01002004" + value
        configData(withTaskID: .configDeviceTime,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the time zone of the device.
    /// - Parameters:
    ///   - timeZone: -24~28  //(The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00.eg:timeZone = -23 ,--> UTC-11:30)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimeZone(_ timeZone: Int,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if timeZone < -24 || timeZone > 28 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let zoneString = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(timeZone)
        let commandString = "ed01002101" + zoneString
        configData(withTaskID: .configTimeZone,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    /// - Parameters:
    ///   - interval: 1Min~14400Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configHeartbeatInterval(_ interval: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let intervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01002202" + intervalValue
        configData(withTaskID: .configHeartbeatInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Indicator Settings.
    /// - Parameters:
    ///   - settingsProtocol: 指示灯开关状态.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configIndicatorSettings(_ settingsProtocol: MKAISwiftIndicatorSettingsProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01002307"
            + (settingsProtocol.lowPower ? "01" : "00")
            + (settingsProtocol.charging ? "01" : "00")
            + (settingsProtocol.fullCharged ? "01" : "00")
            + (settingsProtocol.broadcast ? "01" : "00")
            + (settingsProtocol.inFix ? "01" : "00")
            + (settingsProtocol.fixSuccess ? "01" : "00")
            + (settingsProtocol.fixFailed ? "01" : "00")
        configData(withTaskID: .configIndicatorSettings,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Choice of how to power on using magnets.
    /// - Parameters:
    ///   - method: method
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMagnetTurnOnMethod(_ method: MKAISwiftMagnetTurnOnMethod,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(method.rawValue), byteLen: 1)
        let commandString = "ed01002401" + value
        configData(withTaskID: .configMagnetTurnOnMethod,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Turn off Device by button.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTurnOffDeviceByButtonStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100250101" : "ed0100250100")
        configData(withTaskID: .configTurnOffDeviceByButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Shut-Down Payload.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configShutDownPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0100260101" : "ed0100260100")
        configData(withTaskID: .configShutDownPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis sensor wake-up conditions.
    /// - Parameters:
    ///   - threshold: 1 x 16ms ~20 x 16ms
    ///   - duration: 1 x 10ms ~ 10 x 10ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configThreeAxisWakeupConditions(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 1 || threshold > 20 || duration < 1 || duration > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002802" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisWakeupConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure three-axis data motion detection judgment parameters.
    /// - Parameters:
    ///   - threshold: 10 x 2mg ~ 250 x 2mg
    ///   - duration: 1 x 5ms ~ 50 x 5ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configThreeAxisMotionParameters(_ threshold: Int,
                                                   duration: Int,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        if threshold < 10 || threshold > 250 || duration < 1 || duration > 50 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let thresholdString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let durationString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 1)
        let commandString = "ed01002902" + thresholdString + durationString
        configData(withTaskID: .configThreeAxisMotionParameters,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Continuity Transfer Function.(*When the device encounters network disconnection or power failure, whether continue to transfer the data that hadn't been uploaded before when it is connected to the network or powered up again.)
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configContinuityTransferFunctionStatus(_ isOn: Bool,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed01002a0101" : "ed01002a0100")
        configData(withTaskID: .configContinuityTransferFunctionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Battery Reset.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_batteryReset(sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .batteryReset,
                   data: "ed01010000",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.(LW011-MT only)
    /// - Parameters:
    ///   - prompt: prompt
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerPrompt(_ prompt: MKAISwiftLowPowerPrompt,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01010401" + MKSwiftBleSDKAdopter.fetchHexValue(UInt(prompt.rawValue), byteLen: 1)
        configData(withTaskID: .configLowPowerPrompt,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    ///  Whether to trigger a heartbeat when the device is low on battery.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerPayloadStatus(_ isOn: Bool,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101060101" : "ed0101060100")
        configData(withTaskID: .configLowPowerPayloadStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    /// - Parameters:
    ///   - interval: 1×30mins ~ 255×30mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerPayloadInterval(_ interval: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 255 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01010701" + value
        configData(withTaskID: .configLowPowerPayloadInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Automatically power on after charging.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAutoPowerOnAfterCharging(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0101080101" : "ed0101080100")
        configData(withTaskID: .configAutoPowerOnAfterCharging,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Voltage Threshold.
    /// - Parameters:
    ///   - threshold: 44~64,unit:0.05v. 44=2.2v, 64=3.2v.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerLoRaVoltageThreshold(_ threshold: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01010a01" + value
        configData(withTaskID: .configLowPowerLoRaVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Min. Sample Interval.
    /// - Parameters:
    ///   - interval: 1Min~1440Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerLoRaMinSampleInterval(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01010b02" + value
        configData(withTaskID: .configLowPowerLoRaMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power LoRa Sample Times.
    /// - Parameters:
    ///   - times: 1~100.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerLoRaSampleTimes(_ times: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01010c01" + value
        configData(withTaskID: .configLowPowerLoRaSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power GPS Voltage Threshold.
    /// - Parameters:
    ///   - threshold: 44~64,unit:0.05v. 44=2.2v, 64=3.2v.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerGPSVoltageThreshold(_ threshold: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if threshold < 44 || threshold > 64 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(threshold), byteLen: 1)
        let commandString = "ed01010e01" + value
        configData(withTaskID: .configLowPowerGPSVoltageThreshold,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power GPS Min. Sample Interval.
    /// - Parameters:
    ///   - interval: 1Min~1440Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerGPSMinSampleInterval(_ interval: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 1440 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01010f02" + value
        configData(withTaskID: .configLowPowerGPSMinSampleInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low Power GPS Sample Times.
    /// - Parameters:
    ///   - times: 1~100.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerGPSSampleTimes(_ times: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 100 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01011001" + value
        configData(withTaskID: .configLowPowerGPSSampleTimes,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Ble Params

    /// Do you need a password when configuring the device connection.
    /// - Parameters:
    ///   - need: need
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configNeedPassword(_ need: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (need ? "ed0102000101" : "ed0102000100")
        configData(withTaskID: .configNeedPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the connection password of device.
    /// - Parameters:
    ///   - password: 8-character ascii code
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPassword(_ password: String,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(password) || password.utf16.count != 8 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandData = asciiHexString(password)
        let commandString = "ed01020108" + commandData
        configData(withTaskID: .configPassword,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast timeout time in Bluetooth configuration mode.
    /// - Parameters:
    ///   - timeout: 1Min~60Mins
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBroadcastTimeout(_ timeout: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if timeout < 1 || timeout > 60 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 1)
        let commandString = "ed01020201" + value
        configData(withTaskID: .configBroadcastTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBeaconStatus(_ isOn: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0102030101" : "ed0102030100")
        configData(withTaskID: .configBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the Adv Interval of the device.
    /// - Parameters:
    ///   - interval: 1 x 100ms ~ 100 x 100ms
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAdvInterval(_ interval: Int,
                                     sucBlock: @escaping () -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 100 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01020401" + value
        configData(withTaskID: .configAdvInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the txPower of device.
    /// - Parameters:
    ///   - txPower: txPower
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTxPower(_ txPower: MKAISwiftTxPower,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01020501" + MKAISwiftSDKDataAdopter.fetchTxPower(txPower)
        configData(withTaskID: .configTxPower,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the broadcast name of the device.
    /// - Parameters:
    ///   - deviceName: 0~20 ascii characters
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDeviceName(_ deviceName: String,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if deviceName.utf16.count > 20 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let tempString = asciiHexString(deviceName)
        var lenString = String(format: "%1lx", deviceName.utf16.count)
        if lenString.count == 1 {
            lenString = "0" + lenString
        }
        let commandString = "ed010206" + lenString + tempString
        configData(withTaskID: .configDeviceName,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// Configure Gps fix strategy of the device.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGpsFixStrategy(_ strategy: MKAISwiftGpsFixStrategy,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01030001" + value
        configData(withTaskID: .configGpsFixStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Periodic Mode reporting interval.
    /// - Parameters:
    ///   - interval: 30s~86400s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPeriodicModeReportInterval(_ interval: Int64,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 30 || interval > 86400 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01032104" + value
        configData(withTaskID: .configPeriodicModeReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Timing Mode Reporting Time Point.
    /// - Parameters:
    ///   - dataList: up to 10 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingModeReportingTimePoint(_ dataList: [MKAISwiftTimingModeReportingTimePointProtocol],
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = MKAISwiftSDKDataAdopter.fetchTimingModeReportingTimePoint(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010331" + dataString
        configData(withTaskID: .configTimingModeReportingTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsNotifyEventOnStart(_ isOn: Bool,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103400101" : "ed0103400100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Start.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsFixOnStart(_ isOn: Bool,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103410101" : "ed0103410100")
        configData(withTaskID: .configMotionModeEventsFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On Start.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeNumberOfFixOnStart(_ number: Int,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01034301" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnStart,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsNotifyEventInTrip(_ isOn: Bool,
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103500101" : "ed0103500100")
        configData(withTaskID: .configMotionModeEventsNotifyEventInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix In Trip.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsFixInTrip(_ isOn: Bool,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103510101" : "ed0103510100")
        configData(withTaskID: .configMotionModeEventsFixInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval In Trip.
    /// - Parameters:
    ///   - interval: 10s~86400s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeReportIntervalInTrip(_ interval: Int64,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 86400 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 4)
        let commandString = "ed01035304" + value
        configData(withTaskID: .configMotionModeReportIntervalInTrip,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Notify Event On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsNotifyEventOnEnd(_ isOn: Bool,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103600101" : "ed0103600100")
        configData(withTaskID: .configMotionModeEventsNotifyEventOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On End.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsFixOnEnd(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103610101" : "ed0103610100")
        configData(withTaskID: .configMotionModeEventsFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Report Interval On End.
    /// - Parameters:
    ///   - interval: 10s~300s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeReportIntervalOnEnd(_ interval: Int,
                                                       sucBlock: @escaping () -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        if interval < 10 || interval > 300 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01036302" + value
        configData(withTaskID: .configMotionModeReportIntervalOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Number Of Fix On End.
    /// - Parameters:
    ///   - number: 1~10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeNumberOfFixOnEnd(_ number: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if number < 1 || number > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(number), byteLen: 1)
        let commandString = "ed01036401" + value
        configData(withTaskID: .configMotionModeNumberOfFixOnEnd,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Motion Mode Trip End Timeout.
    /// - Parameters:
    ///   - time: 1~180(Unit:10s)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeTripEndTimeout(_ time: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if time < 1 || time > 180 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(time), byteLen: 1)
        let commandString = "ed01036501" + value
        configData(withTaskID: .configMotionModeTripEndTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMotionModeEventsFixOnStationaryState(_ isOn: Bool,
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0103700101" : "ed0103700100")
        configData(withTaskID: .configMotionModeEventsFixOnStationaryState,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Report Interval On Stationary.
    /// - Parameters:
    ///   - interval: 1Min~14400Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configReportIntervalOnStationary(_ interval: Int,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        if interval < 1 || interval > 14400 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01037202" + value
        configData(withTaskID: .configReportIntervalOnStationary,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Scan Fliter

    /// Configure the Scanning Type/PHY.
    /// - Parameters:
    ///   - mode: mode
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configScanningPHYType(_ mode: MKAISwiftPHYMode,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let type = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mode.rawValue), byteLen: 1)
        let commandString = "ed01040001" + type
        configData(withTaskID: .configScanningPHYType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than rssi dBm.
    /// - Parameters:
    ///   - rssi: -127 dBm ~ 0 dBm.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configRssiFilterValue(_ rssi: Int,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        if rssi < -127 || rssi > 0 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let rssiValue = MKSwiftBleSDKAdopter.hexStringFromSignedNumber(rssi)
        let commandString = "ed01040101" + rssiValue
        configData(withTaskID: .configRssiFilterValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterRelationship(_ relationship: MKAISwiftFilterRelationship,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(relationship.rawValue), byteLen: 1)
        let commandString = "ed01040201" + value
        configData(withTaskID: .configFilterRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByMacPreciseMatch(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104100101" : "ed0104100100")
        configData(withTaskID: .configFilterByMacPreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByMacReverseFilter(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104110101" : "ed0104110100")
        configData(withTaskID: .configFilterByMacReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    /// - Parameters:
    ///   - macList: You can set up to 10 filters.1-6 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterMACAddressList(_ macList: [String],
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if macList.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        var macString = ""
        if !macList.isEmpty {
            for mac in macList {
                if (mac.utf16.count % 2 != 0) || !MKValidator.isValidString(mac)
                    || mac.utf16.count > 12 || !MKSwiftBleSDKAdopter.checkHexCharacter(mac) {
                    failedBlock(MKAISwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(mac.utf16.count / 2), byteLen: 1)
                macString += (tempLen + mac)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(macString.utf16.count / 2), byteLen: 1)
        let commandString = "ed010412" + dataLen + macString
        configData(withTaskID: .configFilterMACAddressList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByAdvNamePreciseMatch(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104180101" : "ed0104180100")
        configData(withTaskID: .configFilterByAdvNamePreciseMatch,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByAdvNameReverseFilter(_ isOn: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104190101" : "ed0104190100")
        configData(withTaskID: .configFilterByAdvNameReverseFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of Adv Name.
    /// - Parameters:
    ///   - nameList: You can set up to 10 filters.1-20 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterAdvNameList(_ nameList: [String],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if nameList.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if nameList.isEmpty {
            //无列表
            configData(withTaskID: .configFilterAdvNameList,
                       data: "ee01041a010000",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        var nameString = ""
        for name in nameList {
            if !MKValidator.isValidString(name) || name.utf16.count > 20
                || !MKSwiftBleSDKAdopter.asciiString(name) {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
            let nameAscii = asciiHexString(name)
            let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(nameAscii.utf16.count / 2), byteLen: 1)
            nameString += (tempLen + nameAscii)
        }
        let totalLen = nameString.utf16.count / 2
        var totalNum = totalLen / maxDataLen
        if totalLen % maxDataLen != 0 {
            totalNum += 1
        }
        var commandList: [String] = []
        for i in 0..<totalNum {
            let tempString: String
            if i == totalNum - 1 {
                //最后一帧
                tempString = String(nameString.dropFirst(i * 2 * maxDataLen))
            } else {
                tempString = (nameString as NSString).substring(with: NSRange(location: i * 2 * maxDataLen,
                                                                             length: 2 * maxDataLen))
            }
            commandList.append(tempString)
        }
        let totalNumberHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(totalNum), byteLen: 1)
        // 分帧下发，每 50ms 发送一帧，全部发送完成后等待设备的最终应答
        let queue = DispatchQueue(label: "filterNameListQueue")
        for (commandIndex, tempCommandString) in commandList.enumerated() {
            queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandIndex)) {
                guard let characteristic = MKAISwiftCentralManager.shared.peripheral()?.mk_ai_custom else {
                    return
                }
                let indexHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(commandIndex), byteLen: 1)
                let totalLenHex = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tempCommandString.utf16.count / 2), byteLen: 1)
                let commandString = "ee01041a" + totalNumberHex + indexHex + totalLenHex + tempCommandString
                MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandString,
                                                                        characteristic: characteristic,
                                                                        type: .withResponse)
            }
        }
        queue.asyncAfter(deadline: .now() + .milliseconds(50 * commandList.count)) {
            let operation = MKAISwiftOperation(operationID: .configFilterAdvNameList, commandBlock: {
            }, completeBlock: { error, returnData in
                if let error = error {
                    failedBlock(error)
                    return
                }
                let resultDic = returnData as? [String: Any]
                let success = (resultDic?["success"] as? Bool) ?? false
                if !success {
                    failedBlock(MKAISwiftError.operation("Set params error"))
                    return
                }
                sucBlock()
            })
            MKSwiftBleBaseCentralManager.shared.addOperation(operation)
        }
    }

    /// Switch status of filter by iBeacon.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBeaconStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104200101" : "ed0104200100")
        configData(withTaskID: .configFilterByBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBeaconMajorWithMinValue(_ minValue: Int,
                                                         maxValue: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042104" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBeaconMinorWithMinValue(_ minValue: Int,
                                                         maxValue: Int,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01042204" + minString + maxString
        configData(withTaskID: .configFilterByBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBeaconUUID(_ uuid: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if uuid.utf16.count > 32 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.utf16.count % 2 != 0 {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.utf16.count / 2), byteLen: 1)
        let commandString = "ed010423" + lenString + uuid
        configData(withTaskID: .configFilterByBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByUIDStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104280101" : "ed0104280100")
        configData(withTaskID: .configFilterByUIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    /// - Parameters:
    ///   - namespaceID: 0~10 Bytes
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByUIDNamespaceID(_ namespaceID: String,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if namespaceID.utf16.count > 20 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(namespaceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(namespaceID) || namespaceID.utf16.count % 2 != 0 {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(namespaceID.utf16.count / 2), byteLen: 1)
        let commandString = "ed010429" + lenString + namespaceID
        configData(withTaskID: .configFilterByUIDNamespaceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    /// - Parameters:
    ///   - instanceID: 0~6 Bytes
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByUIDInstanceID(_ instanceID: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if instanceID.utf16.count > 12 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(instanceID) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(instanceID) || instanceID.utf16.count % 2 != 0 {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(instanceID.utf16.count / 2), byteLen: 1)
        let commandString = "ed01042a" + lenString + instanceID
        configData(withTaskID: .configFilterByUIDInstanceID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByURLStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104300101" : "ed0104300100")
        configData(withTaskID: .configFilterByURLStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    /// - Parameters:
    ///   - content: 0~100 Characters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByURLContent(_ content: String,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if content.utf16.count > 100 || !MKSwiftBleSDKAdopter.asciiString(content) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if content.utf16.count == 0 {
            configData(withTaskID: .configFilterByURLContent,
                       data: "ed01043100",
                       sucBlock: sucBlock,
                       failedBlock: failedBlock)
            return
        }
        let tempString = asciiHexString(content)
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.utf16.count), byteLen: 1)
        let commandString = "ed010431" + lenString + tempString
        configData(withTaskID: .configFilterByURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByTLMStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104380101" : "ed0104380100")
        configData(withTaskID: .configFilterByTLMStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    /// - Parameters:
    ///   - version: version
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByTLMVersion(_ version: MKAISwiftFilterByTLMVersion,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        var versionString = "00"
        if version == .version0 {
            versionString = "01"
        } else if version == .version1 {
            versionString = "02"
        }
        let commandString = "ed01043901" + versionString
        configData(withTaskID: .configFilterByTLMVersion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-iBeacon.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPBeaconStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104400101" : "ed0104400100")
        configData(withTaskID: .configFilterByBXPBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of BXP-iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPBeaconMajorWithMinValue(_ minValue: Int,
                                                            maxValue: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044104" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of BXP-iBeacon.
    /// - Parameters:
    ///   - minValue: 0~65535(isOn=YES)
    ///   - maxValue: minValue~65535(isOn=YES)
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPBeaconMinorWithMinValue(_ minValue: Int,
                                                            maxValue: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01044204" + minString + maxString
        configData(withTaskID: .configFilterByBXPBeaconMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// UUID status of filter by BXP-iBeacon.
    /// - Parameters:
    ///   - uuid: 0~16 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPBeaconUUID(_ uuid: String,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if uuid.utf16.count > 32 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if MKValidator.isValidString(uuid) {
            if !MKSwiftBleSDKAdopter.checkHexCharacter(uuid) || uuid.utf16.count % 2 != 0 {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(uuid.utf16.count / 2), byteLen: 1)
        let commandString = "ed010443" + lenString + uuid
        configData(withTaskID: .configFilterByBXPBeaconUUID,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-ACC device.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPAccFilterStatus(_ isOn: Bool,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104500101" : "ed0104500100")
        configData(withTaskID: .configBXPAccFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The filter status of the BeaconX Pro-T&H device.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPTHFilterStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104580101" : "ed0104580100")
        configData(withTaskID: .configBXPTHFilterStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP Device Info.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPDeviceInfoStatus(_ isOn: Bool,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104600101" : "ed0104600100")
        configData(withTaskID: .configFilterByBXPDeviceInfoStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP Button.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPButtonStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104680101" : "ed0104680100")
        configData(withTaskID: .configFilterByBXPButtonStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BXP-Button type filter content.
    /// - Parameters:
    ///   - singlePress: Filter Single Press alarm message switch.
    ///   - doublePress: Filter Double Press alarm message switch
    ///   - longPress: Filter Long Press alarm message switch
    ///   - abnormalInactivity: Abnormal Inactivity
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPButtonAlarmStatus(_ singlePress: Bool,
                                                      doublePress: Bool,
                                                      longPress: Bool,
                                                      abnormalInactivity: Bool,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01046904"
            + (singlePress ? "01" : "00")
            + (doublePress ? "01" : "00")
            + (longPress ? "01" : "00")
            + (abnormalInactivity ? "01" : "00")
        configData(withTaskID: .configFilterByBXPButtonAlarmStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-T&S TagID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByBXPTagIDStatus(_ isOn: Bool,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104700101" : "ed0104700100")
        configData(withTaskID: .configFilterByBXPTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Precise Match Tag ID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPreciseMatchTagIDStatus(_ isOn: Bool,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104710101" : "ed0104710100")
        configData(withTaskID: .configPreciseMatchTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Reverse Filter Tag ID.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configReverseFilterTagIDStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104720101" : "ed0104720100")
        configData(withTaskID: .configReverseFilterTagIDStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of BXP-T&S TagID.
    /// - Parameters:
    ///   - tagIDList: You can set up to 10 filters.1-6 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterBXPTagIDList(_ tagIDList: [String],
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if tagIDList.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        var tagIDString = ""
        if !tagIDList.isEmpty {
            for tagID in tagIDList {
                if (tagID.utf16.count % 2 != 0) || !MKValidator.isValidString(tagID)
                    || tagID.utf16.count > 12 || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                    failedBlock(MKAISwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagID.utf16.count / 2), byteLen: 1)
                tagIDString += (tempLen + tagID)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(tagIDString.utf16.count / 2), byteLen: 1)
        let commandString = "ed010473" + dataLen + tagIDString
        configData(withTaskID: .configFilterBXPTagIDList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-Tof.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByTofStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104780101" : "ed0104780100")
        configData(withTaskID: .configFilterByTofStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Filtered list of BXP-Tof.
    /// - Parameters:
    ///   - codeList: You can set up to 10 filters.1-2 Bytes.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterBXPTofList(_ codeList: [String],
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if codeList.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        var codeString = ""
        if !codeList.isEmpty {
            for code in codeList {
                if (code.utf16.count % 2 != 0) || !MKValidator.isValidString(code)
                    || code.utf16.count > 4 || !MKSwiftBleSDKAdopter.checkHexCharacter(code) {
                    failedBlock(MKAISwiftError.operation("Params error"))
                    return
                }
                let tempLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(code.utf16.count / 2), byteLen: 1)
                codeString += (tempLen + code)
            }
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(codeString.utf16.count / 2), byteLen: 1)
        let commandString = "ed010479" + dataLen + codeString
        configData(withTaskID: .configFilterBXPTofList,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-PIR.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104800101" : "ed0104800100")
        configData(withTaskID: .configFilterByPirStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Detection Status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirDetectionStatus(_ status: MKAISwiftDetectionStatus,
                                                    sucBlock: @escaping () -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048101" + valueString
        configData(withTaskID: .configFilterByPirDetectionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Sensor Sensitivity of filter by MK-PIR.
    /// - Parameters:
    ///   - sensitivity: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirSensorSensitivity(_ sensitivity: MKAISwiftSensorSensitivity,
                                                      sucBlock: @escaping () -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sensitivity.rawValue), byteLen: 1)
        let commandString = "ed01048201" + valueString
        configData(withTaskID: .configFilterByPirSensorSensitivity,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Door status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirDoorStatus(_ status: MKAISwiftDoorStatus,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048301" + valueString
        configData(withTaskID: .configFilterByPirDoorStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Delay response status of filter by MK-PIR.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirDelayResponseStatus(_ status: MKAISwiftDelayResponseStatus,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01048401" + valueString
        configData(withTaskID: .configFilterByPirDelayResponseStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Major filter range of MK-PIR.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirMajorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048504" + minString + maxString
        configData(withTaskID: .configFilterByPirMajor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Minor filter range of MK-PIR.
    /// - Parameters:
    ///   - minValue: 0~65535
    ///   - maxValue: minValue~65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByPirMinorMinValue(_ minValue: Int,
                                                  maxValue: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if minValue < 0 || minValue > 65535 || maxValue < minValue || maxValue > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(minValue), byteLen: 2)
        let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(maxValue), byteLen: 2)
        let commandString = "ed01048604" + minString + maxString
        configData(withTaskID: .configFilterByPirMinor,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by Nano Beacon Info.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByNanoBeaconStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104900101" : "ed0104900100")
        configData(withTaskID: .configFilterByNanoBeaconStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Adv Type of filter by Nano Beacon.
    /// - Parameters:
    ///   - type: type
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByNanoBeaconAdvType(_ type: MKAISwiftNanoBeaconAdvType,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(type.rawValue), byteLen: 1)
        let commandString = "ed01049101" + valueString
        configData(withTaskID: .configFilterByNanoBeaconAdvType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Trigger status of filter by Nano Beacon.
    /// - Parameters:
    ///   - status: status
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByNanoBeaconTriggerStatus(_ status: MKAISwiftNanoBeaconTriggerStatus,
                                                         sucBlock: @escaping () -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(status.rawValue), byteLen: 1)
        let commandString = "ed01049201" + valueString
        configData(withTaskID: .configFilterByNanoBeaconTriggerStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByOtherStatus(_ isOn: Bool,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0104f80101" : "ed0104f80100")
        configData(withTaskID: .configFilterByOtherStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    /// - Parameters:
    ///   - relationship: relationship
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByOtherRelationship(_ relationship: MKAISwiftFilterByOther,
                                                   sucBlock: @escaping () -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        let type = MKAISwiftSDKDataAdopter.parseOtherRelationshipToCmd(relationship)
        let commandString = "ed0104f901" + type
        configData(withTaskID: .configFilterByOtherRelationship,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Current filter conditions.
    /// - Parameters:
    ///   - conditions: conditions
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configFilterByOtherConditions(_ conditions: [MKAISwiftBLEFilterRawDataProtocol],
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if conditions.count > 3 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        var dataContent = ""
        for condition in conditions {
            if !MKAISwiftSDKDataAdopter.isConfirmRawFilterProtocol(condition) {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
            let start = MKSwiftBleSDKAdopter.fetchHexValue(UInt(condition.minIndex), byteLen: 1)
            let end = MKSwiftBleSDKAdopter.fetchHexValue(UInt(condition.maxIndex), byteLen: 1)
            let content = condition.dataType + start + end + condition.rawData
            let tempLenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(content.utf16.count / 2), byteLen: 1)
            dataContent += (tempLenString + content)
        }
        let lenString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataContent.utf16.count / 2), byteLen: 1)
        let commandString = "ed0104fa" + lenString + dataContent
        configData(withTaskID: .configFilterByOtherConditions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 设备lorawan信息设置

    /// Configure the region information of LoRaWAN.
    /// - Parameters:
    ///   - region: region
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configRegion(_ region: MKAISwiftLoRaWANRegion,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed01050101" + MKAISwiftSDKDataAdopter.lorawanRegionString(region)
        configData(withTaskID: .configRegion,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN network access type.
    /// - Parameters:
    ///   - modem: modem
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configModem(_ modem: MKAISwiftLoRaWANModem,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        let commandString = (modem == .abp) ? "ed0105020101" : "ed0105020102"
        configData(withTaskID: .configModem,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - devEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDEVEUI(_ devEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devEUI) || devEUI.utf16.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devEUI) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050308" + devEUI
        configData(withTaskID: .configDEVEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - appEUI: Hexadecimal characters, length must be 16.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAPPEUI(_ appEUI: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appEUI) || appEUI.utf16.count != 16
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appEUI) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050408" + appEUI
        configData(withTaskID: .configAPPEUI,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - appKey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAPPKEY(_ appKey: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appKey) || appKey.utf16.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appKey) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050510" + appKey
        configData(withTaskID: .configAPPKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - devAddr: Hexadecimal characters, length must be 8.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDEVADDR(_ devAddr: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(devAddr) || devAddr.utf16.count != 8
            || !MKSwiftBleSDKAdopter.checkHexCharacter(devAddr) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050604" + devAddr
        configData(withTaskID: .configDEVADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAPPSKEY(_ appSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appSkey) || appSkey.utf16.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050710" + appSkey
        configData(withTaskID: .configAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configNWKSKEY(_ nwkSkey: String,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(nwkSkey) || nwkSkey.utf16.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01050810" + nwkSkey
        configData(withTaskID: .configNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the class type of the LoRaWAN.
    /// - Parameters:
    ///   - classType: classType
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configClassType(_ classType: MKAISwiftLoRaWANClassType,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        // Class A. --> 00，Class C. --> 02
        let commandString = (classType.rawValue == 1) ? "ed0105090102" : "ed0105090100"
        configData(withTaskID: .configClassType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLorawanADRACKLimit(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050a01" + valueString
        configData(withTaskID: .configLorawanADRACKLimit,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - value: 1~255
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLorawanADRACKDelay(_ value: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if value < 1 || value > 255 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let valueString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(value), byteLen: 1)
        let commandString = "ed01050b01" + valueString
        configData(withTaskID: .configLorawanADRACKDelay,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the CH of LoRaWAN.It is only used for US915,AU915,CN470.
    /// - Parameters:
    ///   - chlValue: Minimum value of CH.0 ~ 95
    ///   - chhValue: Maximum value of CH. chlValue ~ 95
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configCHL(_ chlValue: Int,
                             CHH chhValue: Int,
                             sucBlock: @escaping () -> Void,
                             failedBlock: @escaping (Error) -> Void) {
        if chlValue < 0 || chlValue > 95 || chhValue < chlValue || chhValue > 95 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chlValue), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(chhValue), byteLen: 1)
        let commandString = "ed01052002" + lowValue + highValue
        configData(withTaskID: .configCHValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the DR of LoRaWAN.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    /// - Parameters:
    ///   - drValue: 0~5
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDR(_ drValue: Int,
                            sucBlock: @escaping () -> Void,
                            failedBlock: @escaping (Error) -> Void) {
        if drValue < 0 || drValue > 5 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(drValue), byteLen: 1)
        let commandString = "ed01052101" + value
        configData(withTaskID: .configDRValue,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure LoRaWAN uplink data sending strategy.
    /// - Parameters:
    ///   - isOn: ADR is on.
    ///   - transmissions: 1/2
    ///   - DRL: When the ADR switch is off, the range is 0~6.
    ///   - DRH: When the ADR switch is off, the range is DRL~6
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configUplinkStrategy(_ isOn: Bool,
                                        transmissions: Int,
                                        DRL: Int,
                                        DRH: Int,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        if !isOn && (DRL < 0 || DRL > 6 || DRH < DRL || DRH > 6 || transmissions < 1 || transmissions > 2) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let lowValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRL), byteLen: 1)
        let highValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(DRH), byteLen: 1)
        let transmissionsValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(transmissions), byteLen: 1)
        let commandString = "ed01052204" + (isOn ? "01" : "00") + transmissionsValue + lowValue + highValue
        configData(withTaskID: .configUplinkStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// It is only used for EU868,CN779, EU433 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDutyCycleStatus(_ isOn: Bool,
                                         sucBlock: @escaping () -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105230101" : "ed0105230100")
        configData(withTaskID: .configDutyCycleStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure multicase group switch status.
    /// - Parameters:
    ///   - isOn: isOn.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMulticaseGroupStatus(_ isOn: Bool,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0105300101" : "ed0105300100")
        configData(withTaskID: .configMulticaseGroupStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the McAddr of multicase group.
    /// - Parameters:
    ///   - mcAddr: Hexadecimal characters, length must be 8.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMcADDR(_ mcAddr: String,
                                sucBlock: @escaping () -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(mcAddr) || mcAddr.utf16.count != 8
            || !MKSwiftBleSDKAdopter.checkHexCharacter(mcAddr) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01053104" + mcAddr
        configData(withTaskID: .configMcADDR,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the APPSKEY of multicase group.
    /// - Parameters:
    ///   - appSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMcAPPSKEY(_ appSkey: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(appSkey) || appSkey.utf16.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(appSkey) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01053210" + appSkey
        configData(withTaskID: .configMcAPPSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure the NWKSKEY of multicase group.
    /// - Parameters:
    ///   - nwkSkey: Hexadecimal characters, length must be 32.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configMcNWKSKEY(_ nwkSkey: String,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        if !MKValidator.isValidString(nwkSkey) || nwkSkey.utf16.count != 32
            || !MKSwiftBleSDKAdopter.checkHexCharacter(nwkSkey) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01053310" + nwkSkey
        configData(withTaskID: .configMcNWKSKEY,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Time Sync Interval.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimeSyncInterval(_ interval: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054001" + value
        configData(withTaskID: .configTimeSyncInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Configure Network Check Interval Of Lorawan.
    /// - Parameters:
    ///   - interval: 0h~255h.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLorawanNetworkCheckInterval(_ interval: Int,
                                                     sucBlock: @escaping () -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        if interval < 0 || interval > 255 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 1)
        let commandString = "ed01054101" + value
        configData(withTaskID: .configNetworkCheckInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Device Information Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDeviceInfoPayloadType(_ messageType: MKAISwiftMessageType,
                                               maxRetransmissionTimes times: Int,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055002" + messageValue + timeValue
        configData(withTaskID: .configDeviceInfoPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Heartbeat Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configHeartbeatPayloadType(_ messageType: MKAISwiftMessageType,
                                              maxRetransmissionTimes times: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055102" + messageValue + timeValue
        configData(withTaskID: .configHeartbeatPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Low-Power Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configLowPowerPayloadType(_ messageType: MKAISwiftMessageType,
                                             maxRetransmissionTimes times: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055202" + messageValue + timeValue
        configData(withTaskID: .configLowPowerPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Event Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configEventPayloadType(_ messageType: MKAISwiftMessageType,
                                          maxRetransmissionTimes times: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055402" + messageValue + timeValue
        configData(withTaskID: .configEventPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Positioning Payload Type.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPositioningPayloadType(_ messageType: MKAISwiftMessageType,
                                                maxRetransmissionTimes times: Int,
                                                sucBlock: @escaping () -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055502" + messageValue + timeValue
        configData(withTaskID: .configPositioningPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// GPS Limit Payload Type.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGPSLimitPayloadType(_ messageType: MKAISwiftMessageType,
                                             maxRetransmissionTimes times: Int,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055b02" + messageValue + timeValue
        configData(withTaskID: .configGPSLimitPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Beacon Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBeaconPayloadType(_ messageType: MKAISwiftMessageType,
                                           maxRetransmissionTimes times: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055c02" + messageValue + timeValue
        configData(withTaskID: .configBeaconPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAlarmPayloadType(_ messageType: MKAISwiftMessageType,
                                          maxRetransmissionTimes times: Int,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055e02" + messageValue + timeValue
        configData(withTaskID: .configAlarmPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Gateway Connect Payload Message Type Settings.
    /// - Parameters:
    ///   - messageType: messageType
    ///   - times: Max Retransmission Times.1~4.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGatewayPayloadType(_ messageType: MKAISwiftMessageType,
                                            maxRetransmissionTimes times: Int,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        if times < 1 || times > 4 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let messageValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(messageType.rawValue), byteLen: 1)
        let timeValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(times), byteLen: 1)
        let commandString = "ed01055f02" + messageValue + timeValue
        configData(withTaskID: .configGatewayPayloadType,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Other application

    /// Temperature and humidity sampling switch status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTHFunctionStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0106500101" : "ed0106500100")
        configData(withTaskID: .configTHFunctionStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Temperature and humidity sampling frequency.
    /// - Parameters:
    ///   - sampleRate: 1Min ~ 10 Mins.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTHSampleRate(_ sampleRate: Int,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        if sampleRate < 1 || sampleRate > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let intervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(sampleRate), byteLen: 1)
        let commandString = "ed01065101" + intervalValue
        configData(withTaskID: .configTHSampleRate,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Scan Params

    /// Scan & Report Strategies.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configScanReportStrategy(_ strategy: MKAISwiftScanReportStrategy,
                                            sucBlock: @escaping () -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01070101" + value
        configData(withTaskID: .configScanReportStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Duplicate Data Filter.
    /// - Parameters:
    ///   - filter: filter
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDuplicateDataFilter(_ filter: MKAISwiftDuplicateDataFilter,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(filter.rawValue), byteLen: 1)
        let commandString = "ed01070201" + value
        configData(withTaskID: .configDuplicateDataFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Data retention strategy when the report interval isn't enough to upload all the data for the current reporting cycle.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configDataRetentionStrategy(_ strategy: MKAISwiftDataRetentionStrategy,
                                               sucBlock: @escaping () -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01070301" + value
        configData(withTaskID: .configDataRetentionStrategy,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Report Data Max Length.
    /// - Parameters:
    ///   - level: level
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configReportDataMaxLength(_ level: MKAISwiftReportDataMaxLengthType,
                                             sucBlock: @escaping () -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(level.rawValue), byteLen: 1)
        let commandString = "ed01070401" + value
        configData(withTaskID: .configReportDataMaxLength,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// BXP devices can upload broadcast datas independently.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPUploadBroadcastStatus(_ isOn: Bool,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0107050101" : "ed0107050100")
        configData(withTaskID: .configBXPUploadBroadcastStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Duplicate Data Filter.
    /// - Parameters:
    ///   - strategy: strategy
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAlarmDuplicateDataFilter(_ strategy: MKAISwiftDuplicateDataFilter,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(strategy.rawValue), byteLen: 1)
        let commandString = "ed01070601" + value
        configData(withTaskID: .configAlarmDuplicateDataFilter,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm Duplicate Data judge cycle.
    /// - Parameters:
    ///   - cycle: 1s ~ 5s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAlarmDuplicateDataCycle(_ cycle: Int,
                                                 sucBlock: @escaping () -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        if cycle < 1 || cycle > 5 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(cycle), byteLen: 1)
        let commandString = "ed01070701" + value
        configData(withTaskID: .configAlarmDuplicateDataCycle,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Alarm function switch status.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configAlarmSwitchStatus(_ isOn: Bool,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0107080101" : "ed0107080100")
        configData(withTaskID: .configAlarmSwitchStatus,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Scan & Immediately Report(Bluetooth Scan Duration).
    /// - Parameters:
    ///   - duration: 3s ~ 65535s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingScanImmediatelyReportDuration(_ duration: Int,
                                                             sucBlock: @escaping () -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        if duration < 3 || duration > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let durationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        let commandString = "ed01071002" + durationValue
        configData(withTaskID: .configTimingScanImmediatelyReportDuration,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Scan & Immediately Report(Bluetooth Scan Time Point).
    /// - Parameters:
    ///   - dataList: up to 48 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingScanImmediatelyReportTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol],
                                                              sucBlock: @escaping () -> Void,
                                                              failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 48 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = scanTimePointString(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010711" + dataString
        configData(withTaskID: .configTimingScanImmediatelyReportTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Scan & Immediately Report(Bluetooth Scan Duration & Bluetooth Scan Interval).
    /// - Parameters:
    ///   - duration: Bluetooth Scan Duration, 3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - interval: Bluetooth Scan Interval,3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPeriodicScanImmediatelyReportDuration(_ duration: Int,
                                                               interval: Int,
                                                               sucBlock: @escaping () -> Void,
                                                               failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 65535 || duration < 3 || duration > 65535 || interval < duration {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let durationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        let intervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01071804" + durationValue + intervalValue
        configData(withTaskID: .configPeriodicScanImmediatelyReportParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Scan Always On & Periodic Report.(Report Interval)
    /// - Parameters:
    ///   - interval: 3s ~ 65535s
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configScanAlwaysOnPeriodicReportInterval(_ interval: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let intervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01072002" + intervalValue
        configData(withTaskID: .configScanAlwaysOnPeriodicReportInterval,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Scan & Immediately Report(Bluetooth Scan Duration & Bluetooth Scan Interval & Report Duration).
    /// - Parameters:
    ///   - scanDuration: Bluetooth Scan Duration, 3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - scanInterval: Bluetooth Scan Interval,3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - reportInterval: Report Interval,3s ~ 65535s.The Report Interval shouldn't be less than Bluetooth Scan Interval.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPeriodicScanPeriodicReportDuration(_ scanDuration: Int,
                                                            scanInterval: Int,
                                                            reportInterval: Int,
                                                            sucBlock: @escaping () -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        if scanInterval < 3 || scanInterval > 65535 || scanDuration < 3 || scanDuration > 65535 || scanInterval < scanDuration {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        if reportInterval < 3 || reportInterval > 65535 || reportInterval < scanInterval {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let durationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(scanDuration), byteLen: 2)
        let scanIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(scanInterval), byteLen: 2)
        let reportIntervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(reportInterval), byteLen: 2)
        let commandString = "ed01072806" + durationValue + scanIntervalValue + reportIntervalValue
        configData(withTaskID: .configPeriodicScanPeriodicReportParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Scan Always On & Timing Report.
    /// - Parameters:
    ///   - dataList: up to 24 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configScanAlwaysOnTimingReportTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol],
                                                           sucBlock: @escaping () -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 24 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = scanTimePointString(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010730" + dataString
        configData(withTaskID: .configScanAlwaysOnTimingReportTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Bluetooth scan duration.)
    /// - Parameters:
    ///   - duration: 3s~65535s.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingScanTimingReportDuration(_ duration: Int,
                                                        sucBlock: @escaping () -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        if duration < 3 || duration > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let durationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        let commandString = "ed01073802" + durationValue
        configData(withTaskID: .configTimingScanTimingReportDuration,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Bluetooth Scan Time Point.)
    /// - Parameters:
    ///   - dataList: up to 48 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingScanTimingReportScanTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol],
                                                             sucBlock: @escaping () -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 48 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = scanTimePointString(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010739" + dataString
        configData(withTaskID: .configTimingScanTimingReportScanTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Report Scan Time Point.)
    /// - Parameters:
    ///   - dataList: up to 24 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTimingScanTimingReportReportTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol],
                                                               sucBlock: @escaping () -> Void,
                                                               failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 24 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = scanTimePointString(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01073a" + dataString
        configData(withTaskID: .configTimingScanTimingReportReportTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Scan & Timing Report(Bluetooth Scan Duration & Bluetooth Scan Interval).
    /// - Parameters:
    ///   - duration: Bluetooth Scan Duration, 3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - interval: Bluetooth Scan Interval,3s ~ 65535s.The Bluetooth Scan Interval shouldn't be less than Bluetooth Scan Duration.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPeriodicScanTimingReportDuration(_ duration: Int,
                                                          interval: Int,
                                                          sucBlock: @escaping () -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        if interval < 3 || interval > 65535 || duration < 3 || duration > 65535 || interval < duration {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let durationValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(duration), byteLen: 2)
        let intervalValue = MKSwiftBleSDKAdopter.fetchHexValue(UInt(interval), byteLen: 2)
        let commandString = "ed01074004" + durationValue + intervalValue
        configData(withTaskID: .configPeriodicScanTimingReportParams,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Periodic Scan & Timing Report.(Report Scan Time Point.)
    /// - Parameters:
    ///   - dataList: up to 24 groups of filters.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configPeriodicScanTimingReportReportTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol],
                                                                 sucBlock: @escaping () -> Void,
                                                                 failedBlock: @escaping (Error) -> Void) {
        if dataList.count > 24 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let dataString = scanTimePointString(dataList)
        if !MKValidator.isValidString(dataString) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed010741" + dataString
        configData(withTaskID: .configPeriodicScanTimingReportReportTimePoint,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by iBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBeaconContent(_ contentProtocol: MKAISwiftBeaconContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = beaconContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075002" + value
        configData(withTaskID: .configBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-UID data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configUIDContent(_ contentProtocol: MKAISwiftUIDContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = uidContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075101" + value
        configData(withTaskID: .configUIDContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-URL data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configURLContent(_ contentProtocol: MKAISwiftURLContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = urlContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075201" + value
        configData(withTaskID: .configURLContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-TLM data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configTLMContent(_ contentProtocol: MKAISwiftTLMContentProtocol,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        let value = tlmContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075302" + value
        configData(withTaskID: .configTLMContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-ACC data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPACCContent(_ contentProtocol: MKAISwiftBXPACCContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = bxpACCContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075402" + value
        configData(withTaskID: .configBXPACCContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-TH data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPTHContent(_ contentProtocol: MKAISwiftBXPTHContentProtocol,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let value = bxpTHContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075502" + value
        configData(withTaskID: .configBXPTHContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Device Info data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPDeviceInfoContent(_ contentProtocol: MKAISwiftBXPDeviceInfoContentProtocol,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        let value = bxpDeviceInfoContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075602" + value
        configData(withTaskID: .configBXPDeviceInfoContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tag data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPTagContent(_ contentProtocol: MKAISwiftBXPTagContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = bxpTagContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075702" + value
        configData(withTaskID: .configBXPTagContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tof data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPTofContent(_ contentProtocol: MKAISwiftBXPTofContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = bxpTofContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075902" + value
        configData(withTaskID: .configBXPTofContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Pir data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPPirContent(_ contentProtocol: MKAISwiftBXPPirContentProtocol,
                                       sucBlock: @escaping () -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        let value = bxpPirContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075a02" + value
        configData(withTaskID: .configBXPPirContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-iBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPBeaconContent(_ contentProtocol: MKAISwiftBXPBeaconContentProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = bxpBeaconContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075b02" + value
        configData(withTaskID: .configBXPBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by BXP-Button data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configBXPButtonContent(_ contentProtocol: MKAISwiftBXPButtonContentProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = bxpButtonContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075c03" + value
        configData(withTaskID: .configBXPButtonContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by NanoBeacon data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configNanoBeaconContent(_ contentProtocol: MKAISwiftNanoBeaconProtocol,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        let value = nanoBeaconContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01075d02" + value
        configData(withTaskID: .configNanoBeaconContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by Other Type data.
    /// - Parameters:
    ///   - contentProtocol: protocol
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configOtherTypeContent(_ contentProtocol: MKAISwiftBaseContentProtocol,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        let value = otherTypeContentString(contentProtocol)
        if !MKValidator.isValidString(value) {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let commandString = "ed01077001" + value
        configData(withTaskID: .configOtherTypeContent,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Content reported by Other Type  Block Options data.
    /// - Parameters:
    ///   - options: options.Max:10
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configOtherBlockOptions(_ options: [MKAISwiftOtherTypeBlockDataProtocol],
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        if options.count > 10 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        var string = ""
        for option in options {
            if !isConfirmOtherBlockProtocol(option) {
                failedBlock(MKAISwiftError.operation("Params error"))
                return
            }
            let dataType = option.dataType
            let maxString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(option.maxIndex), byteLen: 1)
            let minString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(option.minIndex), byteLen: 1)
            string = string + dataType + minString + maxString
        }
        let dataLen = MKSwiftBleSDKAdopter.fetchHexValue(UInt(string.utf16.count / 2), byteLen: 1)
        let commandString = "ed010771" + dataLen + string
        configData(withTaskID: .configOtherBlockOptions,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - 定位参数

    /// GPS Extreme Mode.
    /// - Parameters:
    ///   - isOn: isOn
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGPSExtremeMode(_ isOn: Bool,
                                        sucBlock: @escaping () -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        let commandString = (isOn ? "ed0108010101" : "ed0108010100")
        configData(withTaskID: .configGPSExtremeMode,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// L76K GPS Fix Positioning Timeout.
    /// - Parameters:
    ///   - timeout: 30s~600s.
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGPSFixPositioningTimeout(_ timeout: Int,
                                                  sucBlock: @escaping () -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        if timeout < 30 || timeout > 600 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeout), byteLen: 2)
        let commandString = "ed01083002" + value
        configData(withTaskID: .configGPSFixPositioningTimeout,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// L76K GPS Fix PDOP.
    /// - Parameters:
    ///   - pdop: 5~100
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_configGPSFixPDOP(_ pdop: Int,
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        if pdop < 5 || pdop > 100 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(pdop), byteLen: 1)
        let commandString = "ed01083101" + value
        configData(withTaskID: .configGPSFixPDOP,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    // MARK: - Storage

    /// Read the data stored by the device every day.
    /// - Parameters:
    ///   - days: 1 ~ 65535
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readNumberOfDaysStoredData(_ days: Int,
                                              sucBlock: @escaping () -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        if days < 1 || days > 65535 {
            failedBlock(MKAISwiftError.operation("Params error"))
            return
        }
        let value = MKSwiftBleSDKAdopter.fetchHexValue(UInt(days), byteLen: 2)
        let commandString = "ed01090002" + value
        configData(withTaskID: .readNumberOfDaysStoredData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Clear all data stored in the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_clearAllDatas(sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        configData(withTaskID: .clearAllDatas,
                   data: "ed01090100",
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }

    /// Pause/resume data transmission of local data.
    /// - Parameters:
    ///   - pause: true:pause, false:resume
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_pauseSendLocalData(_ pause: Bool,
                                      sucBlock: @escaping () -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        let commandString = (pause ? "ed0109020100" : "ed0109020101")
        configData(withTaskID: .pauseSendLocalData,
                   data: commandString,
                   sucBlock: sucBlock,
                   failedBlock: failedBlock)
    }
}

// MARK: - Private method

private extension MKAISwiftInterface {

    /// 下发写指令并处理设备返回结果
    static func configData(withTaskID taskID: MKAISwiftTaskOperationID,
                           data: String,
                           sucBlock: (() -> Void)?,
                           failedBlock: @escaping (Error) -> Void) {
        let characteristic = MKAISwiftCentralManager.shared.peripheral()?.mk_ai_custom
        MKAISwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: characteristic,
                                                         commandData: data,
                                                         successBlock: { returnData in
            let result = returnData["result"] as? [String: Any]
            let successValue = result?["success"]
            var success = false
            if let flag = successValue as? Bool {
                success = flag
            } else if let flag = successValue as? NSNumber {
                success = flag.boolValue
            } else if let flag = successValue as? String {
                success = (flag == "1" || flag == "01" || flag.lowercased() == "true")
            }
            if !success {
                failedBlock(MKAISwiftError.operation("Set params error"))
                return
            }
            sucBlock?()
        }, failureBlock: failedBlock)
    }

    /// 字符串逐字符转换为 ascii 十六进制串
    static func asciiHexString(_ content: String) -> String {
        var result = ""
        for asciiCode in content.utf16 {
            result += String(format: "%1lx", asciiCode)
        }
        return result
    }

    /// bool 转二进制字符
    static func bitString(_ value: Bool) -> String {
        value ? "1" : "0"
    }

    /// 广播数据上报内容指令（对应 OC `MKAISDKDataAdopter fetchScanTimePoint:`）
    static func scanTimePointString(_ dataList: [MKAISwiftScanTimePointProtocol]) -> String {
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(dataList.count), byteLen: 1)
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 5 {
                return ""
            }
            let timeValue: Int
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 144
            } else {
                timeValue = 6 * data.hour + data.minuteGear
            }
            let timeString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 1)
            resultString += timeString
        }
        return resultString
    }

    /// 校验 Other 的 block 过滤条件（对应 OC `MKAISDKDataAdopter isConfirmOtherBlockProtocol:`）
    static func isConfirmOtherBlockProtocol(_ blockProtocol: MKAISwiftOtherTypeBlockDataProtocol) -> Bool {
        if blockProtocol.dataType.isEmpty {
            //新需求，DataType为空等同于00，
            blockProtocol.dataType = "00"
        }
        if blockProtocol.dataType.count != 2 || !MKSwiftBleSDKAdopter.checkHexCharacter(blockProtocol.dataType) {
            return false
        }
        if blockProtocol.minIndex < 1 || blockProtocol.minIndex > 29 || blockProtocol.maxIndex < 1 || blockProtocol.maxIndex > 29 {
            return false
        }
        if blockProtocol.maxIndex < blockProtocol.minIndex {
            return false
        }
        return true
    }

    /// iBeacon 上报内容（对应 OC `MKAISDKDataAdopter fetchBeaconContentString:`）
    static func beaconContentString(_ contentProtocol: MKAISwiftBeaconContentProtocol) -> String {
        let lowString = bitString(contentProtocol.advertising)
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
            + bitString(contentProtocol.uuid)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "0000000" + bitString(contentProtocol.response)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// UID 上报内容（对应 OC `MKAISDKDataAdopter fetchUIDContentString:`）
    static func uidContentString(_ contentProtocol: MKAISwiftUIDContentProtocol) -> String {
        let binary = bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.instanceID)
            + bitString(contentProtocol.namespaceID)
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// URL 上报内容（对应 OC `MKAISDKDataAdopter fetchURLContentString:`）
    static func urlContentString(_ contentProtocol: MKAISwiftURLContentProtocol) -> String {
        let binary = "0"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.url)
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// TLM 上报内容（对应 OC `MKAISDKDataAdopter fetchTLMContentString:`）
    static func tlmContentString(_ contentProtocol: MKAISwiftTLMContentProtocol) -> String {
        let lowString = bitString(contentProtocol.secCnt)
            + bitString(contentProtocol.advCnt)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.version)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "000000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-iBeacon 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPBeaconContentString:`）
    static func bxpBeaconContentString(_ contentProtocol: MKAISwiftBXPBeaconContentProtocol) -> String {
        let lowString = bitString(contentProtocol.txPower)
            + bitString(contentProtocol.measured)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
            + bitString(contentProtocol.uuid)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "00000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.advInterval)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-Device Info 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPDeviceInfoContentString:`）
    static func bxpDeviceInfoContentString(_ contentProtocol: MKAISwiftBXPDeviceInfoContentProtocol) -> String {
        let lowString = bitString(contentProtocol.deviceProperty)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.firmwareVersion)
            + bitString(contentProtocol.switchStatus)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-ACC 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPACCContentString:`）
    static func bxpACCContentString(_ contentProtocol: MKAISwiftBXPACCContentProtocol) -> String {
        let lowString = bitString(contentProtocol.sampleRate)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.axisData)
            + bitString(contentProtocol.motionThreshold)
            + bitString(contentProtocol.fullScale)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-TH 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPTHContentString:`）
    static func bxpTHContentString(_ contentProtocol: MKAISwiftBXPTHContentProtocol) -> String {
        let lowString = bitString(contentProtocol.temperature)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.advInterval)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.txPower)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "00000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.humidity)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-Button 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPButtonContentString:`）
    static func bxpButtonContentString(_ contentProtocol: MKAISwiftBXPButtonContentProtocol) -> String {
        let lowString = bitString(contentProtocol.firmwareType)
            + bitString(contentProtocol.deviceID)
            + bitString(contentProtocol.triggerCount)
            + bitString(contentProtocol.statusFlag)
            + bitString(contentProtocol.frameType)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let centerString = bitString(contentProtocol.txPower)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.rangingData)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.axisData)
            + bitString(contentProtocol.motionThreshold)
            + bitString(contentProtocol.fullScale)
            + bitString(contentProtocol.deviceName)
        let highString = "000000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString)
            + MKSwiftBleSDKAdopter.getHexByBinary(centerString)
            + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// NanoBeacon 上报内容（对应 OC `MKAISDKDataAdopter fetchNanoBeaconContentString:`）
    static func nanoBeaconContentString(_ contentProtocol: MKAISwiftNanoBeaconProtocol) -> String {
        let lowString = bitString(contentProtocol.secCnt)
            + bitString(contentProtocol.temperature)
            + bitString(contentProtocol.voltage)
            + bitString(contentProtocol.advType)
            + bitString(contentProtocol.mfgID)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "000000"
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.triggerStatus)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-Tag 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPTagContentString:`）
    static func bxpTagContentString(_ contentProtocol: MKAISwiftBXPTagContentProtocol) -> String {
        let lowString = bitString(contentProtocol.temperature)
            + bitString(contentProtocol.axisData)
            + bitString(contentProtocol.motionCount)
            + bitString(contentProtocol.hallCount)
            + bitString(contentProtocol.sensorStatus)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "00"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.tagID)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.humidity)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-Tof 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPTofContentString:`）
    static func bxpTofContentString(_ contentProtocol: MKAISwiftBXPTofContentProtocol) -> String {
        let lowString = bitString(contentProtocol.user)
            + bitString(contentProtocol.ranging)
            + bitString(contentProtocol.battery)
            + bitString(contentProtocol.beacon)
            + bitString(contentProtocol.mfg)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "0000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.subType)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// BXP-Pir 上报内容（对应 OC `MKAISDKDataAdopter fetchBXPPirContentString:`）
    static func bxpPirContentString(_ contentProtocol: MKAISwiftBXPPirContentProtocol) -> String {
        let lowString = bitString(contentProtocol.battery)
            + bitString(contentProtocol.sensorDetection)
            + bitString(contentProtocol.sensorSensitivity)
            + bitString(contentProtocol.doorStatus)
            + bitString(contentProtocol.pirDelayResponse)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        let highString = "00"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.deviceName)
            + bitString(contentProtocol.rssi1m)
            + bitString(contentProtocol.minor)
            + bitString(contentProtocol.major)
        return MKSwiftBleSDKAdopter.getHexByBinary(highString) + MKSwiftBleSDKAdopter.getHexByBinary(lowString)
    }

    /// Other Type 上报内容（对应 OC `MKAISDKDataAdopter fetchOtherTypeContentString:`）
    static func otherTypeContentString(_ contentProtocol: MKAISwiftBaseContentProtocol) -> String {
        let string = "000"
            + bitString(contentProtocol.response)
            + bitString(contentProtocol.advertising)
            + bitString(contentProtocol.timestamp)
            + bitString(contentProtocol.rssi)
            + bitString(contentProtocol.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }
}
