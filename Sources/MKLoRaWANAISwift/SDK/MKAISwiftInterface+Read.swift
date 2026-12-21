//
//  MKAISwiftInterface+Read.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 读接口（对应 OC `MKAIInterface.h` 中的全部 `+ ai_readXxxWithSucBlock:failedBlock:`）

public extension MKAISwiftInterface {

    // MARK: - Device Service Information

    /// Read product model
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readDeviceModel(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addReadTaskWithTaskID(.readDeviceModel,
                                                             characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_deviceModel,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device firmware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFirmware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addReadTaskWithTaskID(.readFirmware,
                                                             characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_firmware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device hardware information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readHardware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addReadTaskWithTaskID(.readHardware,
                                                             characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_hardware,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device software information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readSoftware(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addReadTaskWithTaskID(.readSoftware,
                                                             characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_software,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    /// Read device manufacturer information
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readManufacturer(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addReadTaskWithTaskID(.readManufacturer,
                                                             characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_manufacturer,
                                                             successBlock: { sucBlock($0) },
                                                             failureBlock: failedBlock)
    }

    // MARK: - System

    /// Read the mac address of the device.
    ///
    /// ```
    /// [
    ///   "macAddress": "AA:BB:CC:DD:EE:FF"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMacAddress(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMacAddress,
                 cmdFlag: "0015",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the low power status of the device.
    ///
    /// ```
    /// [
    ///   "status": "0",     //"0":No low power status  "1":Low power status
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerStatus,
                 cmdFlag: "0016",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the time zone of the device.
    ///
    /// ```
    /// [
    ///   "timeZone": -23       //UTC-11:30
    /// ]
    /// //-24~28((The time zone is in units of 30 minutes, UTC-12:00~UTC+14:00))
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimeZone(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimeZone,
                 cmdFlag: "0021",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Heartbeat Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",      //Unit:min
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readHeartbeatInterval(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatInterval,
                 cmdFlag: "0022",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Indicator Settings.
    ///
    /// ```
    /// [
    ///   "lowPower": true,
    ///   "charging": true,
    ///   "broadcast": true,
    ///   "inFix": true,
    ///   "fixSuccess": true,
    ///   "fixFailed": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readIndicatorSettings(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readIndicatorSettings,
                 cmdFlag: "0023",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Magnet turn on method.
    ///
    /// ```
    /// [
    ///   "method": "0",  //"0":Multiple approaches  "1":Continuous approach
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMagnetTurnOnMethod(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMagnetTurnOnMethod,
                 cmdFlag: "0024",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Turn off Device by button.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTurnOffDeviceByButtonStatus(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTurnOffDeviceByButtonStatus,
                 cmdFlag: "0025",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Shut-Down Payload.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readShutDownPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readShutDownPayloadStatus,
                 cmdFlag: "0026",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis sensor wake-up conditions.
    ///
    /// ```
    /// [
    ///   "threshold": threshold,        //x 16mg
    ///   "duration": duration,          //x 10ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readThreeAxisWakeupConditions(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisWakeupConditions,
                 cmdFlag: "0028",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read three-axis data motion detection judgment parameters.
    ///
    /// ```
    /// [
    ///   "threshold": threshold,        //x 2mg
    ///   "duration": duration,          //x 5ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readThreeAxisMotionParameters(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readThreeAxisMotionParameters,
                 cmdFlag: "0029",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Continuity Transfer Function.(*When the device encounters network disconnection or power failure, whether continue to transfer the data that hadn't been uploaded before when it is connected to the network or powered up again.)
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readContinuityTransferFunctionStatus(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readContinuityTransferFunctionStatus,
                 cmdFlag: "002a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read battery voltage.
    ///
    /// ```
    /// [
    ///   "voltage": "3000",        //Unit:mV
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBatteryVoltage(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryVoltage,
                 cmdFlag: "0040",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the PCBA Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPCBAStatus(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPCBAStatus,
                 cmdFlag: "0041",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Selftest Status of the device.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readSelftestStatus(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSelftestStatus,
                 cmdFlag: "0042",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the temperature.
    ///
    /// ```
    /// [
    ///   "isOn": true,        //Whether the function is open. If this function is close, the temperature will be empty.
    ///   "temperature": "20",        //Unit:℃
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTemperature(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTemperature,
                 cmdFlag: "0043",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the humidity.
    ///
    /// ```
    /// [
    ///   "isOn": true,        //Whether the function is open. If this function is close, the humidity will be empty.
    ///   "humidity": "20",        //Unit:%
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readHumidity(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHumidity,
                 cmdFlag: "0045",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the solar borad's charging current.
    ///
    /// ```
    /// [
    ///   "current": "20",        //Unit:mA
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readSolarBoardChargingCurrent(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readSolarBoardChargingCurrent,
                 cmdFlag: "0046",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Battery

    /// Current Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",         //Device working times.(Unit:s)
    ///   "advCount": "65535",          //The number of Bluetooth broadcasts by the device.
    ///   "scanTime": "65535".          //The bluetooth scan duration.(Unit:s)
    ///   "redIndicateTotalTime": "65535".          //The red indicate light operates total time.(Unit:s)
    ///   "greenIndicateTotalTime": "65535".          //The green indicate light operates total time.(Unit:s)
    ///   "blueIndicateTotalTime": "65535".          //The blue indicate light operates total time.(Unit:s)
    ///   "axisSleepTimes": "11111",       //Three-axis sensor sleep times.(Unit:s)
    ///   "axisWakeupTimes": "11111",       //Three-axis sensor wake-up times.(Unit:s)
    ///   "loraSendCount": "10000",     //Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",      //Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "batteryPower": "33500"       //Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBatteryInformation,
                 cmdFlag: "0101",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Last Cycle Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",         //Device working times.(Unit:s)
    ///   "advCount": "65535",          //The number of Bluetooth broadcasts by the device.
    ///   "scanTime": "65535".          //The bluetooth scan duration.(Unit:s)
    ///   "redIndicateTotalTime": "65535".          //The red indicate light operates total time.(Unit:s)
    ///   "greenIndicateTotalTime": "65535".          //The green indicate light operates total time.(Unit:s)
    ///   "blueIndicateTotalTime": "65535".          //The blue indicate light operates total time.(Unit:s)
    ///   "axisSleepTimes": "11111",       //Three-axis sensor sleep times.(Unit:s)
    ///   "axisWakeupTimes": "11111",       //Three-axis sensor wake-up times.(Unit:s)
    ///   "loraSendCount": "10000",     //Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",      //Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "batteryPower": "33500"       //Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLastCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLastCycleBatteryInformation,
                 cmdFlag: "0102",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// All Cycles Battery Information.
    ///
    /// ```
    /// [
    ///   "workTimes": "65535",         //Device working times.(Unit:s)
    ///   "advCount": "65535",          //The number of Bluetooth broadcasts by the device.
    ///   "scanTime": "65535".          //The bluetooth scan duration.(Unit:s)
    ///   "redIndicateTotalTime": "65535".          //The red indicate light operates total time.(Unit:s)
    ///   "greenIndicateTotalTime": "65535".          //The green indicate light operates total time.(Unit:s)
    ///   "blueIndicateTotalTime": "65535".          //The blue indicate light operates total time.(Unit:s)
    ///   "axisSleepTimes": "11111",       //Three-axis sensor sleep times.(Unit:s)
    ///   "axisWakeupTimes": "11111",       //Three-axis sensor wake-up times.(Unit:s)
    ///   "loraSendCount": "10000",     //Number of LoRaWAN transmissions.
    ///   "loraPowerConsumption": "50000",      //Power consumption of LoRaWAN sending and receiving data.(Unit:mAS)
    ///   "batteryPower": "33500"       //Total battery power consumption.(Unit:0.001mAH)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAllCycleBatteryInformation(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAllCycleBatteryInformation,
                 cmdFlag: "0103",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the power of the device is lower than how much, it is judged as a low power state.(LW011-MT only)
    ///
    /// ```
    /// [
    ///   "prompt": "0",         //"0":10%   "1":20%   "2":30%    "3":40%    "4":50%
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerPrompt(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPrompt,
                 cmdFlag: "0104",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Whether to trigger a heartbeat when the device is low on battery.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerPayloadStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadStatus,
                 cmdFlag: "0106",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low power information packet reporting interval in low power state.
    ///
    /// ```
    /// [
    ///   "interval": "30",  //Unit:x30mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerPayloadInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerPayloadInterval,
                 cmdFlag: "0107",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Automatically power on after charging.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAutoPowerOnAfterCharging(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAutoPowerOnAfterCharging,
                 cmdFlag: "0108",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Voltage Threshold.
    ///
    /// ```
    /// [
    ///   "threshold": "58",  //Unit:0.05v   58=2.9v
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerLoRaVoltageThreshold(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaVoltageThreshold,
                 cmdFlag: "010a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Min. Sample Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",  //Unit:mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerLoRaMinSampleInterval(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaMinSampleInterval,
                 cmdFlag: "010b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power LoRa Sample Times.
    ///
    /// ```
    /// [
    ///   "times": "10",  //Unit:times
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerLoRaSampleTimes(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerLoRaSampleTimes,
                 cmdFlag: "010c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power GPS Voltage Threshold.
    ///
    /// ```
    /// [
    ///   "threshold": "58",  //Unit:0.05v   58=2.9v
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerGPSVoltageThreshold(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSVoltageThreshold,
                 cmdFlag: "010e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power GPS Min. Sample Interval.
    ///
    /// ```
    /// [
    ///   "interval": "60",  //Unit:mins
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerGPSMinSampleInterval(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSMinSampleInterval,
                 cmdFlag: "010f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Low Power GPS Sample Times.
    ///
    /// ```
    /// [
    ///   "times": "10",  //Unit:times
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerGPSSampleTimes(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerGPSSampleTimes,
                 cmdFlag: "0110",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Ble Params

    /// Is a password required when the device is connected.
    ///
    /// ```
    /// [
    ///   "need": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readConnectationNeedPassword(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readConnectationNeedPassword,
                 cmdFlag: "0200",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// When the connected device requires a password, read the current connection password.
    ///
    /// ```
    /// [
    ///   "password": "xxxxxxxxx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPassword(sucBlock: @escaping (Any) -> Void,
                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPassword,
                 cmdFlag: "0201",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast timeout time in Bluetooth configuration mode.
    ///
    /// ```
    /// [
    ///   "timeout": "10"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBroadcastTimeout(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBroadcastTimeout,
                 cmdFlag: "0202",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Beacon status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconStatus,
                 cmdFlag: "0203",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Adv Interval of the device.
    ///
    /// ```
    /// [
    ///   "interval": "1",      //Unit:100ms
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAdvInterval(sucBlock: @escaping (Any) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAdvInterval,
                 cmdFlag: "0204",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the txPower of device.
    ///
    /// ```
    /// [
    ///   "txPower": "0dBm"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTxPower(sucBlock: @escaping (Any) -> Void,
                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTxPower,
                 cmdFlag: "0205",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the broadcast name of the device.
    ///
    /// ```
    /// [
    ///   "deviceName": "MOKO"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readDeviceName(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceName,
                 cmdFlag: "0206",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 模式相关参数

    /// Read the working mode of the device.
    ///
    /// ```
    /// [
    ///   "mode": "0"
    /// ]
    ///
    /// 0：No Report
    /// 1：Periodic Report
    /// 2：Timing Report
    /// 3：Motion Report
    /// 4:Report With Ble Payload
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGpsFixStrategy(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsFixStrategy,
                 cmdFlag: "0300",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Periodic Mode reporting interval.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPeriodicModeReportInterval(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicModeReportInterval,
                 cmdFlag: "0321",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Timing Mode Reporting Time Point.
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear: 0-59
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingModeReportingTimePoint(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingModeReportingTimePoint,
                 cmdFlag: "0331",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On Start.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsNotifyEventOnStart(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnStart,
                 cmdFlag: "0340",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Start.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStart,
                 cmdFlag: "0341",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On Start.
    ///
    /// ```
    /// [
    ///   "number": "1"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeNumberOfFixOnStart(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnStart,
                 cmdFlag: "0343",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event In Trip.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsNotifyEventInTrip(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventInTrip,
                 cmdFlag: "0350",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix In Trip.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsFixInTrip(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixInTrip,
                 cmdFlag: "0351",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval In Trip.
    ///
    /// ```
    /// [
    ///   "interval": "5"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeReportIntervalInTrip(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalInTrip,
                 cmdFlag: "0353",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Notify Event On End.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsNotifyEventOnEnd(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsNotifyEventOnEnd,
                 cmdFlag: "0360",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On End.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnEnd,
                 cmdFlag: "0361",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Report Interval On End.
    ///
    /// ```
    /// [
    ///   "interval": "120"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeReportIntervalOnEnd(sucBlock: @escaping (Any) -> Void,
                                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeReportIntervalOnEnd,
                 cmdFlag: "0363",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Number Of Fix On End.
    ///
    /// ```
    /// [
    ///   "number": "1"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeNumberOfFixOnEnd(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeNumberOfFixOnEnd,
                 cmdFlag: "0364",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Motion Mode Trip End Timeout.(Unit:10s)
    ///
    /// ```
    /// [
    ///   "time": "5"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeTripEndTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeTripEndTimeout,
                 cmdFlag: "0365",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Fix On Stationary State.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMotionModeEventsFixOnStationaryState(sucBlock: @escaping (Any) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMotionModeEventsFixOnStationaryState,
                 cmdFlag: "0370",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Report Interval On Stationary.
    ///
    /// ```
    /// [
    ///   "interval": "120"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readReportIntervalOnStationary(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportIntervalOnStationary,
                 cmdFlag: "0372",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Scan Filter

    /// Read the Scanning Type/PHY.
    ///
    /// ```
    /// [
    ///   "phyType": "0",            //0:1M PHY (BLE 4.x)      1:1M PHY (BLE 5)    2:1M PHY (BLE 4.x + BLE 5)     3:Coded PHY(BLE 5)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readScanningPHYType(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanningPHYType,
                 cmdFlag: "0400",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// The device will uplink valid ADV data with RSSI no less than xx dBm.
    ///
    /// ```
    /// [
    ///   "rssi": "-127"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readRssiFilterValue(sucBlock: @escaping (Any) -> Void,
                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readRssiFilterValue,
                 cmdFlag: "0401",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Broadcast content filtering logic.
    ///
    /// ```
    /// [
    ///   "relationship": "4"
    /// ]
    /// "0": Null
    /// "1": Only MAC
    /// "2": Only ADV Name
    /// "3": Only Raw Data
    /// "4": ADV Name & Raw Data
    /// "5": MAC & ADV Name & Raw Data
    /// "6": ADV Name | Raw Data
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterRelationship(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterRelationship,
                 cmdFlag: "0402",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read switch status of filtered device types.
    ///
    /// ```
    /// [
    ///   "iBeacon": true,
    ///   "uid": true,
    ///   "url": true,
    ///   "tlm": true,
    ///   "bxp_beacon": true,
    ///   "bxp_deviceInfo": true,
    ///   "bxp_acc": true,
    ///   "bxp_th": true,
    ///   "bxp_button": true,
    ///   "bxp_tag": true,
    ///   "nano_beacon": true,
    ///   "other": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterTypeStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterTypeStatus,
                 cmdFlag: "0403",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Mac addresses.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByMacPreciseMatch(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacPreciseMatch,
                 cmdFlag: "0410",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of MAC addresses.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByMacReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByMacReverseFilter,
                 cmdFlag: "0411",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    ///
    /// ```
    /// [
    ///   "macList": [
    ///     "aabb",
    ///     "aabbccdd",
    ///     "ddeeff"
    ///   ],
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterMACAddressList(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterMACAddressList,
                 cmdFlag: "0412",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// A switch to accurately filter Adv Name.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByAdvNamePreciseMatch(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNamePreciseMatch,
                 cmdFlag: "0418",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch for reverse filtering of Adv Name.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByAdvNameReverseFilter(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByAdvNameReverseFilter,
                 cmdFlag: "0419",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of mac addresses.
    ///
    /// ```
    /// [
    ///   "nameList": [
    ///     "moko",
    ///     "LW004-PB",
    ///     "asdf"
    ///   ],
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterAdvNameList(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        MKAISwiftCentralManager.shared.addTaskWithTaskID(.readFilterAdvNameList,
                                                         characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_custom,
                                                         commandData: "ee00041a00",
                                                         successBlock: { returnData in
            let contentList = (returnData["result"] as? [Data]) ?? []
            let advList = MKAISwiftSDKDataAdopter.parseFilterAdvNameList(contentList)
            let resultDic: [String: Any] = [
                "msg": "success",
                "code": "1",
                "result": [
                    "nameList": advList,
                ],
            ]
            sucBlock(resultDic)
        }, failureBlock: failedBlock)
    }

    /// Switch status of filter by iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconStatus,
                 cmdFlag: "0420",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMajorRange,
                 cmdFlag: "0421",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconMinorRange,
                 cmdFlag: "0422",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by iBeacon.
    ///
    /// ```
    /// [
    ///   "uuid": "xx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBeaconUUID,
                 cmdFlag: "0423",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by UID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByUIDStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDStatus,
                 cmdFlag: "0428",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Namespace ID of filter by UID.
    ///
    /// ```
    /// [
    ///   "namespaceID": "aabb"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByUIDNamespaceID(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDNamespaceID,
                 cmdFlag: "0429",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Instance ID of filter by UID.
    ///
    /// ```
    /// [
    ///   "instanceID": "aabb"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByUIDInstanceID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByUIDInstanceID,
                 cmdFlag: "042a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by URL.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByURLStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLStatus,
                 cmdFlag: "0430",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content of filter by URL.
    ///
    /// ```
    /// [
    ///   "url": "moko.com"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByURLContent(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByURLContent,
                 cmdFlag: "0431",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by TLM.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByTLMStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMStatus,
                 cmdFlag: "0438",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// TLM Version of filter by TLM.
    ///
    /// ```
    /// [
    ///   "version": "0",           //"0":Null(Do not filter data)   "1":Unencrypted TLM data. "2":Encrypted TLM data.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByTLMVersion(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByTLMVersion,
                 cmdFlag: "0439",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBXPBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconStatus,
                 cmdFlag: "0440",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBXPBeaconMajorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMajorRange,
                 cmdFlag: "0441",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    ///   "minValue": "00",         //isOn=YES
    ///   "maxValue": "11",         //isOn=YES
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBXPBeaconMinorRange(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconMinorRange,
                 cmdFlag: "0442",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// UUID status of filter by BXP-iBeacon.
    ///
    /// ```
    /// [
    ///   "uuid": "xx"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBXPBeaconUUID(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPBeaconUUID,
                 cmdFlag: "0443",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    static func ai_readBXPAccFilterStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPAccFilterStatus,
                 cmdFlag: "0450",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    static func ai_readBXPTHFilterStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHFilterStatus,
                 cmdFlag: "0458",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    static func ai_readFilterByBXPDeviceInfoStatus(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoFilterStatus,
                 cmdFlag: "0460",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the filter status of the BXP Button Info.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPButtonFilterStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonFilterStatus,
                 cmdFlag: "0468",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the Alarm Filter status of the BXP Button Info.
    ///
    /// ```
    /// [
    ///   "singlePresse": true,
    ///   "doublePresse": true,
    ///   "longPresse": true,
    ///   "abnormal": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPButtonAlarmFilterStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonAlarmFilterStatus,
                 cmdFlag: "0469",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by BXP-TagID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByBXPTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByBXPTagIDStatus,
                 cmdFlag: "0470",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Precise Match Tag ID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPreciseMatchTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPreciseMatchTagIDStatus,
                 cmdFlag: "0471",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Reverse Filter Tag ID.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readReverseFilterTagIDStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReverseFilterTagIDStatus,
                 cmdFlag: "0472",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Filtered list of BXP-TagID addresses.
    ///
    /// ```
    /// [
    ///   "tagIDList": [
    ///     "aabb",
    ///     "aabbccdd",
    ///     "ddeeff"
    ///   ],
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterBXPTagIDList(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTagIDList,
                 cmdFlag: "0473",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter switch.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterBXPTofStatus(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofStatus,
                 cmdFlag: "0478",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP-TOF equipment filter MFG code.
    ///
    /// ```
    /// [
    ///   "codeList": ["AABB","CCDD"]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterBXPTofMfgCodeList(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterBXPTofMfgCodeList,
                 cmdFlag: "0479",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirStatus,
                 cmdFlag: "0480",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Detection Status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0: No motion detected  1:Motion detected   2:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirDetectionStatus(sucBlock: @escaping (Any) -> Void,
                                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDetectionStatus,
                 cmdFlag: "0481",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Sensor Sensitivity of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "sensitivity": "0",            //0:Low 1:Medium 2:High 3:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirSensorSensitivity(sucBlock: @escaping (Any) -> Void,
                                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirSensorSensitivity,
                 cmdFlag: "0482",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Door status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0:Close  1:Open  2:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirDoorStatus(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDoorStatus,
                 cmdFlag: "0483",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Delay response status of filter by MK-PIR.
    ///
    /// ```
    /// [
    ///   "status": "0",            //0:Low delay     1:Medium delay      2:High delay   3:All
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirDelayResponseStatus(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirDelayResponseStatus,
                 cmdFlag: "0484",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Major filter range of MK-PIR.
    ///
    /// ```
    /// [
    ///   "minValue": "00",
    ///   "maxValue": "11",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirMajorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMajorRange,
                 cmdFlag: "0485",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Minor filter range of MK-PIR.
    ///
    /// ```
    /// [
    ///   "minValue": "00",
    ///   "maxValue": "11",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByPirMinorRange(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByPirMinorRange,
                 cmdFlag: "0486",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by Nano Beacon Info.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByNanoBeaconStatus(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconStatus,
                 cmdFlag: "0490",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Adv type of filter by Nano Beacon.
    ///
    /// ```
    /// [
    ///   "type": "0",  //"0":All  "1":Normal Adv Type  "2":Trigger Adv Type
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByNanoBeaconAdvType(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconAdvType,
                 cmdFlag: "0491",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Trigger status of filter by Nano Beacon.
    ///
    /// ```
    /// [
    ///   "status": "0",    //"0":All "1":No Alarm "2":Cut-off Alarm "3":Button Alarm "4":Button Alarm and Cut-off Alarm
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByNanoBeaconTriggerStatus(sucBlock: @escaping (Any) -> Void,
                                                       failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByNanoBeaconTriggerStatus,
                 cmdFlag: "0492",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Switch status of filter by Other.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByOtherStatus(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherStatus,
                 cmdFlag: "04f8",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Add logical relationships for up to three sets of filter conditions.
    ///
    /// ```
    /// [
    ///   "relationship": "0",
    /// ]
    /// 0:A
    /// 1:A & B
    /// 2:A | B
    /// 3:A & B & C
    /// 4:(A & B) | C
    /// 5:A | B | C
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByOtherRelationship(sucBlock: @escaping (Any) -> Void,
                                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherRelationship,
                 cmdFlag: "04f9",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Current filter.
    ///
    /// ```
    /// [
    ///   "conditionList": [
    ///     {
    ///       "type": "00",
    ///       "start": "0"
    ///       "end": "3",
    ///       "data": "001122"
    ///     },
    ///     {
    ///       "type": "03",
    ///       "start": "1"
    ///       "end": "2",
    ///       "data": "0011"
    ///     }
    ///   ]
    /// ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readFilterByOtherConditions(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readFilterByOtherConditions,
                 cmdFlag: "04fa",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - LoRaWAN

    /// Read the current network status of LoRaWAN.
    ///
    /// ```
    /// 0:Connecting
    /// 1:OTAA network access or ABP mode.
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanNetworkStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkStatus,
                 cmdFlag: "0500",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the region information of LoRaWAN.
    ///
    /// ```
    /// 0:AS923
    /// 1:AU915
    /// 2:CN470
    /// 3:CN779
    /// 4:EU433
    /// 5:EU868
    /// 6:KR920
    /// 7:IN865
    /// 8:US915
    /// 9:RU864
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanRegion(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanRegion,
                 cmdFlag: "0501",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read LoRaWAN network access type.
    ///
    /// ```
    /// 1:ABP
    /// 2:OTAA
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanModem(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanModem,
                 cmdFlag: "0502",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanDEVEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVEUI,
                 cmdFlag: "0503",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPEUI of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanAPPEUI(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPEUI,
                 cmdFlag: "0504",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanAPPKEY(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPKEY,
                 cmdFlag: "0505",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the DEVADDR of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanDEVADDR(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDEVADDR,
                 cmdFlag: "0506",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the APPSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanAPPSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanAPPSKEY,
                 cmdFlag: "0507",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the NWKSKEY of LoRaWAN.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanNWKSKEY(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNWKSKEY,
                 cmdFlag: "0508",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read the class type of the LoRaWAN.
    ///
    /// ```
    /// 0:ClassA
    /// 1:ClassB   Currently not supported
    /// 2:ClassC
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanClassType(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanClassType,
                 cmdFlag: "0509",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK LIMIT Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanADRACKLimit(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKLimit,
                 cmdFlag: "050a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read The ADR ACK DELAY Of Lorawan.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanADRACKDelay(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanADRACKDelay,
                 cmdFlag: "050b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan CH.It is only used for US915,AU915,CN470.
    ///
    /// ```
    /// [
    ///   "CHL": 0
    ///   "CHH": 2
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanCH(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanCH,
                 cmdFlag: "0520",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan DR.It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864.
    ///
    /// ```
    /// [
    ///   "DR": 1
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanDR(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDR,
                 cmdFlag: "0521",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Uplink Strategy  Of Lorawan.
    ///
    /// ```
    /// [
    ///   "isOn": isOn,
    ///   "transmissions": transmissions,
    ///   "DRL": DRL,            //DR For Payload Low.
    ///   "DRH": DRH,            //DR For Payload High.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanUplinkStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanUplinkStrategy,
                 cmdFlag: "0522",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan duty cycle status.It is only used for EU868,CN779, EU433 and RU864.
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanDutyCycleStatus(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDutyCycleStatus,
                 cmdFlag: "0523",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read multicase group switch status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMulticaseGroupStatus(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMulticaseGroupStatus,
                 cmdFlag: "0530",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read multicase group address.
    ///
    /// ```
    /// [
    ///   "mcAddr": "11223344"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMcAddr(sucBlock: @escaping (Any) -> Void,
                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMcAddr,
                 cmdFlag: "0531",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read multicase group APPSKEY.
    ///
    /// ```
    /// [
    ///   "appSkey": "2B7E151628AED2A6ABF7158809CF4F3C"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMcAppSkey(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMcAppSkey,
                 cmdFlag: "0532",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read multicase group NWKSKEY.
    ///
    /// ```
    /// [
    ///   "nwkSkey": "2B7E151628AED2A6ABF7158809CF4F3C"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readMcNwkSkey(sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readMcNwkSkey,
                 cmdFlag: "0533",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read lorawan devtime command synchronization interval.(Hour)
    ///
    /// ```
    /// [
    ///   "interval": "55"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanTimeSyncInterval(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanDevTimeSyncInterval,
                 cmdFlag: "0540",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Network Check Interval Of Lorawan.(Hour)
    ///
    /// ```
    /// [
    ///   "interval": "55"
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLorawanNetworkCheckInterval(sucBlock: @escaping (Any) -> Void,
                                                   failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLorawanNetworkCheckInterval,
                 cmdFlag: "0541",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Device Information Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readDeviceInfoMessageType(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDeviceInfoMessageType,
                 cmdFlag: "0550",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Heartbeat Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readHeartbeatMessageType(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readHeartbeatMessageType,
                 cmdFlag: "0551",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Low-Power Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readLowPowerMessageType(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readLowPowerMessageType,
                 cmdFlag: "0552",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Event Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readEventMessageType(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readEventMessageType,
                 cmdFlag: "0554",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Positioning Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   //"0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPositioningPayloadData(sucBlock: @escaping (Any) -> Void,
                                              failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPositioningPayloadData,
                 cmdFlag: "0555",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// GPS Limit Payload Type.
    ///
    /// ```
    /// [
    ///   "type": "0",                   //"0":Unconfirmed "1":Confirmed
    ///   "retransmissionTimes": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGPSLimitPayloadData(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSLimitPayloadData,
                 cmdFlag: "055b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Beacon Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBeaconMessageType(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconMessageType,
                 cmdFlag: "055c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Alarm Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAlarmMessageType(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmMessageType,
                 cmdFlag: "055e",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Read Gateway Connect Payload Message Type Settings.
    ///
    /// ```
    /// [
    ///   "payloadType": "0",           //"0":Unconfirmed   "1":Confirmed
    ///   "number": "1",
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGatewayMessageType(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGatewayMessageType,
                 cmdFlag: "055f",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Other application

    /// Temperature and humidity sampling switch status.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTHFunctionStatus(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTHFunctionStatus,
                 cmdFlag: "0650",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Temperature and humidity sampling frequency.
    ///
    /// ```
    /// [
    ///   "sampleRate": "1",     //Unit:Min.
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTHSampleRate(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTHSampleRate,
                 cmdFlag: "0651",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - Scan Params

    /// Scan & Report Strategies.
    ///
    /// ```
    /// [
    ///   "strategy": "0",
    /// ]
    /// "0": No Scan & No Report
    /// "1": Timing Scan & Immediately Report
    /// "2": Periodic Scan & Immediately Report
    /// "3": Scan Always On & Periodic Report
    /// "4": Periodic Scan & Periodic Report
    /// "5": Scan Always On & Timing Report
    /// "6": Timing Scan & Timing Report
    /// "7": Periodic Scan & Timing Report
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readScanReportStrategies(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanReportStrategies,
                 cmdFlag: "0701",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Duplicate Data Filter.
    ///
    /// ```
    /// [
    ///   "filter": "0",
    /// ]
    ///
    /// "0": None
    /// "1": MAC
    /// "2": MAC+Data Type
    /// "3": MAC+Raw Data
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readDuplicateDataFilter(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDuplicateDataFilter,
                 cmdFlag: "0702",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Data retention strategy when the report interval isn't enough to upload all the data for the current reporting cycle.
    ///
    /// ```
    /// [
    ///   "strategy": "0",           //"0":Current Cycle Priority   "1":Next Cycle Priority
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readDataRetentionStrategy(sucBlock: @escaping (Any) -> Void,
                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readDataRetentionStrategy,
                 cmdFlag: "0703",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Report Data Max Length.
    ///
    /// ```
    /// [
    ///   "level": "0",          //"0":Level 1(115 Bytes)   "1":Level 2(242 Bytes)
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readReportDataMaxLength(sucBlock: @escaping (Any) -> Void,
                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readReportDataMaxLength,
                 cmdFlag: "0704",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// BXP devices can upload broadcast datas independently.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPUploadBroadcast(sucBlock: @escaping (Any) -> Void,
                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPUploadBroadcast,
                 cmdFlag: "0705",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm Duplicate Data Filter.
    ///
    /// ```
    /// [
    ///   "filter": "0",
    /// ]
    ///
    /// "0": None
    /// "1": MAC
    /// "2": MAC+Data Type
    /// "3": MAC+Raw Data
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAlarmDuplicateDataFilter(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmDuplicateDataFilter,
                 cmdFlag: "0706",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm Duplicate Data judge cycle.
    ///
    /// ```
    /// [
    ///   "cycle": "1",  //Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAlarmDuplicateDataCycle(sucBlock: @escaping (Any) -> Void,
                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmDuplicateDataCycle,
                 cmdFlag: "0707",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Alarm function switch status.
    ///
    /// ```
    /// [
    ///   "isOn": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readAlarmSwitchStatus(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readAlarmSwitchStatus,
                 cmdFlag: "0708",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Timing Scan & Immediately Report(Bluetooth Scan Duration).
    ///
    /// ```
    /// [
    ///   "duration": "5",           //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingScanImmediatelyReportDuration(sucBlock: @escaping (Any) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingScanImmediatelyReportDuration,
                 cmdFlag: "0710",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Timing Scan & Immediately Report(Bluetooth Scan Time Point).
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear:  0:00, 1:10, 2:20, 3:30 4:40 5:50
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingScanImmediatelyReportTimePoint(sucBlock: @escaping (Any) -> Void,
                                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingScanImmediatelyReportTimePoint,
                 cmdFlag: "0711",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Periodic Scan & Immediately Report(Bluetooth Scan Duration & Bluetooth Scan Interval).
    ///
    /// ```
    /// [
    ///   "duration": "5",            //Unit:S
    ///   "interval": "10",           //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPeriodicScanImmediatelyReportParams(sucBlock: @escaping (Any) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicScanImmediatelyReportParams,
                 cmdFlag: "0718",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Scan Always On & Periodic Report.(Report Interval)
    ///
    /// ```
    /// [
    ///   "interval": "5",           //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readScanAlwaysOnPeriodicReportInterval(sucBlock: @escaping (Any) -> Void,
                                                          failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanAlwaysOnPeriodicReportInterval,
                 cmdFlag: "0720",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Periodic Scan & Periodic Report(Bluetooth Scan Duration & Bluetooth Scan Interval & Report Interval).
    ///
    /// ```
    /// [
    ///   "scanDuration": "5",            //Unit:S
    ///   "scanInterval": "10",       //Unit:S
    ///   "reportInterval": "10",     //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPeriodicScanPeriodicReportParams(sucBlock: @escaping (Any) -> Void,
                                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicScanPeriodicReportParams,
                 cmdFlag: "0728",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Scan Always On & Timing Report.
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear:  0:00, 1:10, 2:20, 3:30 4:40 5:50
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readScanAlwaysOnTimingReportTimePoint(sucBlock: @escaping (Any) -> Void,
                                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readScanAlwaysOnTimingReportTimePoint,
                 cmdFlag: "0730",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Bluetooth scan duration.)
    ///
    /// ```
    /// [
    ///   "duration": "10",          //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingScanTimingReportDuration(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingScanTimingReportDuration,
                 cmdFlag: "0738",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Bluetooth Scan Time Point.)
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear:  0:00, 1:10, 2:20, 3:30 4:40 5:50
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingScanTimingReportScanTimePoint(sucBlock: @escaping (Any) -> Void,
                                                           failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingScanTimingReportScanTimePoint,
                 cmdFlag: "0739",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Timing Scan & Timing Report.(Report Time Point.)
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear:  0:00, 1:10, 2:20, 3:30 4:40 5:50
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTimingScanTimingReportReportTimePoint(sucBlock: @escaping (Any) -> Void,
                                                             failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTimingScanTimingReportReportTimePoint,
                 cmdFlag: "073a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Periodic Scan & Timing Report(Bluetooth Scan Duration & Bluetooth Scan Interval).
    ///
    /// ```
    /// [
    ///   "duration": "5",            //Unit:S
    ///   "interval": "10",           //Unit:S
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPeriodicScanTimingReportParams(sucBlock: @escaping (Any) -> Void,
                                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicScanTimingReportParams,
                 cmdFlag: "0740",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Periodic Scan & Timing Report.(Report Time Point.)
    ///
    /// ```
    /// [
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 0
    ///   },
    ///   {
    ///     "hour": 0,
    ///     "minuteGear": 1
    ///   }
    /// ]
    ///
    /// hour:0~23,
    /// minuteGear:  0:00, 1:10, 2:20, 3:30 4:40 5:50
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readPeriodicScanTimingReportReportTimePoint(sucBlock: @escaping (Any) -> Void,
                                                               failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readPeriodicScanTimingReportReportTimePoint,
                 cmdFlag: "0741",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by iBeacon data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "uuid": true,
    ///   "major": false,
    ///   "minor": false,
    ///   "measured": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBeaconContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBeaconContent,
                 cmdFlag: "0750",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-UID data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "measured": true,
    ///   "namespaceID": true,
    ///   "instanceID": false,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readUIDContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readUIDContent,
                 cmdFlag: "0751",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-URL data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "measured": true,
    ///   "url": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readURLContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readURLContent,
                 cmdFlag: "0752",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by EddyStone-TLM data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "version": false,
    ///   "battery": false,
    ///   "temperature""true,
    ///   "ADV_CNT": true,
    ///   "SEC_CNT": (YES)
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readTLMContent(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readTLMContent,
                 cmdFlag: "0753",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-ACC data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "sampleRate": true,
    ///   "fullScale": true,
    ///   "motionThreshold": false,
    ///   "axisData": true,
    ///   "battery": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPACCContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPACCContent,
                 cmdFlag: "0754",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-TH data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "temperature": true,
    ///   "humidity": true,
    ///   "battery": false,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPTHContent(sucBlock: @escaping (Any) -> Void,
                                    failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTHContent,
                 cmdFlag: "0755",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-deviceInfo data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "txPower": true,
    ///   "rangingData": false,
    ///   "advInterval": false,
    ///   "battery": true,
    ///   "deviceProperty": true,
    ///   "switchStatus": false,
    ///   "firmwareVersion": true,
    ///   "deviceName": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPDeviceInfoContent(sucBlock: @escaping (Any) -> Void,
                                            failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPDeviceInfoContent,
                 cmdFlag: "0756",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tag data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "sensorStatus": true,
    ///   "hallCount": true,
    ///   "motionCount": true,
    ///   "axisData": true,
    ///   "temperature": true,
    ///   "humidity": true,
    ///   "battery": true,
    ///   "tagID": true,
    ///   "deviceName": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPTagContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTagContent,
                 cmdFlag: "0757",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Tof data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "mfg": true,
    ///   "beacon": true,
    ///   "battery": true,
    ///   "ranging": true,
    ///   "user": true,
    ///   "subType": false,
    ///   "deviceName": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPTofContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPTofContent,
                 cmdFlag: "0759",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Pir data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "pirDelayResponse": true,
    ///   "doorStatus": true,
    ///   "sensorSensitivity": true,
    ///   "sensorDetection": true,
    ///   "battery": true,
    ///   "major": false,
    ///   "minor": true,
    ///   "rssi1m": true,
    ///   "deviceName": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPPirContent(sucBlock: @escaping (Any) -> Void,
                                     failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPPirContent,
                 cmdFlag: "075a",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-iBeacon data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "uuid": true,
    ///   "major": false,
    ///   "minor": false,
    ///   "measured": true,
    ///   "txPower": true,
    ///   "advInterval": false,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPBeaconContent(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPBeaconContent,
                 cmdFlag: "075b",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by BXP-Button data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "frameType": true,
    ///   "statusFlag": true,
    ///   "triggerCount": true,
    ///   "deviceID": true,
    ///   "firmwareType": firmwareType,
    ///   "deviceName": true,
    ///   "fullScale": true,
    ///   "motionThreshold": true,
    ///   "axisData": true,
    ///   "temperature": true,
    ///   "rangingData": true,
    ///   "battery": true,
    ///   "txPower": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readBXPButtonContent(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readBXPButtonContent,
                 cmdFlag: "075c",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by NanoBeacon data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "mfgID": true,
    ///   "advType": true,
    ///   "voltage": true,
    ///   "temperature": true,
    ///   "secCnt": firmwareType,
    ///   "triggerStatus": true,
    ///   "advertising": true,
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readNanoBeaconContent(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readNanoBeaconContent,
                 cmdFlag: "075d",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by Other Type data.
    ///
    /// ```
    /// [
    ///   "macAddress": true,          //Report
    ///   "rssi": false,                 //No Report
    ///   "timestamp": true,
    ///   "advertising": false,
    ///   "response": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readOtherTypeContent(sucBlock: @escaping (Any) -> Void,
                                        failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOtherTypeContent,
                 cmdFlag: "0770",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// Content reported by Other Type  Block Options data.
    ///
    /// ```
    /// [
    ///   "optionList": [
    ///     {
    ///       "type": "00",
    ///       "start": "0"
    ///       "end": "3",
    ///     },
    ///     {
    ///       "type": "03",
    ///       "start": "1"
    ///       "end": "2",
    ///     }
    ///   ]
    /// ]
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readOtherBlockOptions(sucBlock: @escaping (Any) -> Void,
                                         failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readOtherBlockOptions,
                 cmdFlag: "0771",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    // MARK: - 蓝牙定位参数

    /// GPS Extreme Mode.
    ///
    /// ```
    /// [
    ///   "isOn": true
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGpsExtremeMode(sucBlock: @escaping (Any) -> Void,
                                      failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGpsExtremeMode,
                 cmdFlag: "0801",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// L76K GPS Fix Positioning Timeout.
    ///
    /// ```
    /// [
    ///   "timeout": "3",   //Unit:s
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGPSFixPositioningTimeout(sucBlock: @escaping (Any) -> Void,
                                                failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSFixPositioningTimeout,
                 cmdFlag: "0830",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }

    /// L76K GPS Fix PDOP.
    ///
    /// ```
    /// [
    ///   "pdop": "3",   //Unit:0.1
    /// ]
    /// ```
    /// - Parameters:
    ///   - sucBlock: Success callback
    ///   - failedBlock: Failure callback
    static func ai_readGPSFixPDOP(sucBlock: @escaping (Any) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        readData(withTaskID: .readGPSFixPDOP,
                 cmdFlag: "0831",
                 sucBlock: sucBlock,
                 failedBlock: failedBlock)
    }
}

// MARK: - Private method

extension MKAISwiftInterface {

    /// 通过自定义特征下发读命令：`ed00 + cmdFlag + 00`
    private static func readData(withTaskID taskID: MKAISwiftTaskOperationID,
                                 cmdFlag: String,
                                 sucBlock: @escaping (Any) -> Void,
                                 failedBlock: @escaping (Error) -> Void) {
        let commandString = "ed00" + cmdFlag + "00"
        MKAISwiftCentralManager.shared.addTaskWithTaskID(taskID,
                                                         characteristic: MKAISwiftCentralManager.shared.peripheral()?.mk_ai_custom,
                                                         commandData: commandString,
                                                         successBlock: { sucBlock($0) },
                                                         failureBlock: failedBlock)
    }
}
