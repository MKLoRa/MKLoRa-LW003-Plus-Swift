//
//  MKAISwiftTaskAdopter.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 通信数据解析（对应 OC `MKAITaskAdopter`）
public enum MKAISwiftTaskAdopter {

    // MARK: - Public method

    /// 解析读特征返回的数据
    public static func parseReadData(with characteristic: CBCharacteristic) -> [String: Any] {
        guard let readData = characteristic.value else {
            return [:]
        }
        switch characteristic.uuid.uuidString.uppercased() {
        case "2A24":
            // 产品型号
            return dataParserGetDataSuccess(["modeID": utf8String(readData)], .readDeviceModel)
        case "2A26":
            // firmware
            return dataParserGetDataSuccess(["firmware": utf8String(readData)], .readFirmware)
        case "2A27":
            // hardware
            return dataParserGetDataSuccess(["hardware": utf8String(readData)], .readHardware)
        case "2A28":
            // soft ware
            return dataParserGetDataSuccess(["software": utf8String(readData)], .readSoftware)
        case "2A29":
            // manufacturerKey
            return dataParserGetDataSuccess(["manufacturer": utf8String(readData)], .readManufacturer)
        case "AA00":
            // 密码相关
            let content = MKSwiftBleSDKAdopter.hexStringFromData(readData)
            var state = ""
            if content.count == 12 {
                state = hexSubstring(content, 10, 2)
            }
            return dataParserGetDataSuccess(["state": state], .connectPassword)
        case "AA02":
            return parseCustomData(readData)
        default:
            return [:]
        }
    }

    /// 解析写特征返回的数据
    public static func parseWriteData(with characteristic: CBCharacteristic) -> [String: Any] {
        [:]
    }

    // MARK: - 数据解析

    /// 解析自定义特征（AA02）返回的数据
    private static func parseCustomData(_ readData: Data) -> [String: Any] {
        if readData.isEmpty || readData.count < 2 {
            return [:]
        }
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let headerString = hexSubstring(readString, 0, 2)
        if headerString == "ee" {
            // 分包协议
            return parsePacketData(readData)
        }
        if headerString != "ed" {
            return [:]
        }
        let dataLen = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 8, length: 2))
        if readData.count != dataLen + 5 {
            return [:]
        }
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        let content = hexSubstring(readString, 10, dataLen * 2)
        // 不分包协议
        if flag == "00" {
            // 读取
            return parseCustomReadData(content, cmd: cmd, data: readData)
        }
        if flag == "01" {
            return parseCustomConfigData(content, cmd: cmd)
        }
        return [:]
    }

    /// 解析分包数据
    private static func parsePacketData(_ readData: Data) -> [String: Any] {
        let readString = MKSwiftBleSDKAdopter.hexStringFromData(readData)
        let flag = hexSubstring(readString, 2, 2)
        let cmd = hexSubstring(readString, 4, 4)
        if flag == "00" {
            // 读取
            let totalNum = decimalString(readString, 8, 2)
            let index = decimalString(readString, 10, 2)
            let len = MKSwiftBleSDKAdopter.getDecimalWithHex(readString, range: NSRange(location: 12, length: 2))
            if (Int(index) ?? 0) >= (Int(totalNum) ?? 0) {
                return [:]
            }
            var operationID: MKAISwiftTaskOperationID = .default

            var subContentData = Data()
            if 7 + len <= readData.count {
                subContentData = readData.subdata(in: 7..<(7 + len))
            }
            let resultDic: [String: Any] = [
                MKAISwiftTaskAdopterKey.totalNum: totalNum,
                MKAISwiftTaskAdopterKey.totalIndex: index,
                MKAISwiftTaskAdopterKey.content: subContentData,
            ]
            if cmd == "041a" {
                // 读取Adv Name过滤规则
                operationID = .readFilterAdvNameList
            }
            return dataParserGetDataSuccess(resultDic, operationID)
        }
        if flag == "01" {
            // 配置
            var operationID: MKAISwiftTaskOperationID = .default
            let content = hexSubstring(readString, 8, 2)
            let success = (content == "01")

            if cmd == "041a" {
                // 配置Adv Name过滤规则
                operationID = .configFilterAdvNameList
            }
            return dataParserGetDataSuccess(["success": success], operationID)
        }
        return [:]
    }

    /// 解析不分包的读取数据
    private static func parseCustomReadData(_ content: String, cmd: String, data: Data) -> [String: Any] {
        switch cmd {
        case "0015":
            // 读取MAC地址
            let macAddress = hexSubstring(content, 0, 2) + ":"
                + hexSubstring(content, 2, 2) + ":"
                + hexSubstring(content, 4, 2) + ":"
                + hexSubstring(content, 6, 2) + ":"
                + hexSubstring(content, 8, 2) + ":"
                + hexSubstring(content, 10, 2)
            return dataParserGetDataSuccess(["macAddress": macAddress.uppercased()], .readMacAddress)
        case "0016":
            // 读取低电状态
            let resultDic: [String: Any] = [
                "status": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerStatus)
        case "0021":
            // 读取时区
            let resultDic: [String: Any] = [
                "timeZone": MKSwiftBleSDKAdopter.signedHexTurnToInt(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTimeZone)
        case "0022":
            // 读取心跳间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readHeartbeatInterval)
        case "0023":
            // 读取指示灯开关
            let lowPower = hexSubstring(content, 0, 2) == "01"
            let charging = hexSubstring(content, 2, 2) == "01"
            let fullCharged = hexSubstring(content, 4, 2) == "01"
            let broadcast = hexSubstring(content, 6, 2) == "01"
            let inFix = hexSubstring(content, 8, 2) == "01"
            let fixSuccess = hexSubstring(content, 10, 2) == "01"
            let fixFailed = hexSubstring(content, 12, 2) == "01"

            let resultDic: [String: Any] = [
                "lowPower": lowPower,
                "charging": charging,
                "fullCharged": fullCharged,
                "broadcast": broadcast,
                "inFix": inFix,
                "fixSuccess": fixSuccess,
                "fixFailed": fixFailed,
            ]
            return dataParserGetDataSuccess(resultDic, .readIndicatorSettings)
        case "0024":
            // 读取磁铁开机方式选择
            let resultDic: [String: Any] = [
                "method": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readMagnetTurnOnMethod)
        case "0025":
            // 读取按键关机功能
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readTurnOffDeviceByButtonStatus)
        case "0026":
            // 读取关机信息包开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readShutDownPayloadStatus)
        case "0028":
            // 读取三轴唤醒条件
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisWakeupConditions)
        case "0029":
            // 读取运动检测判断
            let resultDic: [String: Any] = [
                "threshold": decimalString(content, 0, 2),
                "duration": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readThreeAxisMotionParameters)
        case "002a":
            // 读取断电续传功能
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readContinuityTransferFunctionStatus)
        case "0040":
            // 读取电池电压
            let resultDic: [String: Any] = [
                "voltage": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBatteryVoltage)
        case "0041":
            // 读取产测状态
            let status = decimalString(content)
            let resultDic: [String: Any] = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readPCBAStatus)
        case "0042":
            // 读取自检故障原因
            let resultDic: [String: Any] = [
                "status": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readSelftestStatus)
        case "0043":
            // 读取温度
            var temperature = ""
            var isOn = false
            if content != "ffff" {
                isOn = true
                temperature = String(format: "%.2f",
                                     Double(MKSwiftBleSDKAdopter.signedHexTurnToInt(content)) * 0.01)
            }
            let resultDic: [String: Any] = [
                "isOn": isOn,
                "temperature": temperature,
            ]
            return dataParserGetDataSuccess(resultDic, .readTemperature)
        case "0045":
            // 读取湿度
            var humidity = ""
            var isOn = false
            if content != "ffff" {
                isOn = true
                humidity = String(format: "%.2f", Double(decimalValue(content)) * 0.01)
            }
            let resultDic: [String: Any] = [
                "isOn": isOn,
                "humidity": humidity,
            ]
            return dataParserGetDataSuccess(resultDic, .readHumidity)
        case "0046":
            // 读取太阳能板充电电流
            let current = decimalString(content)
            let resultDic: [String: Any] = [
                "current": current,
            ]
            return dataParserGetDataSuccess(resultDic, .readSolarBoardChargingCurrent)
        case "0101":
            // 读取电池信息
            return dataParserGetDataSuccess(batteryInformation(content), .readBatteryInformation)
        case "0102":
            // 读取上一周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readLastCycleBatteryInformation)
        case "0103":
            // 读取所有周期电池电量消耗
            return dataParserGetDataSuccess(batteryInformation(content), .readAllCycleBatteryInformation)
        case "0104":
            // 读取低电百分比
            let resultDic: [String: Any] = [
                "prompt": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPrompt)
        case "0106":
            // 读取低电触发心跳开关状态
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPayloadStatus)
        case "0107":
            // 读取低电状态下低电信息包上报间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerPayloadInterval)
        case "0108":
            // 读取充电自动开机功能
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readAutoPowerOnAfterCharging)
        case "010a":
            // 读取LORA低电判定条件-电压值
            let resultDic: [String: Any] = [
                "threshold": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerLoRaVoltageThreshold)
        case "010b":
            // 读取LORA低电判定条件-最小采样间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerLoRaMinSampleInterval)
        case "010c":
            // 读取LORA低电判定条件-连续采样次数
            let resultDic: [String: Any] = [
                "times": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerLoRaSampleTimes)
        case "010e":
            // 读取GPS低电判定条件-电压值
            let resultDic: [String: Any] = [
                "threshold": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerGPSVoltageThreshold)
        case "010f":
            // 读取GPS低电判定条件-最小采样间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerGPSMinSampleInterval)
        case "0110":
            // 读取GPS低电判定条件-连续采样次数
            let resultDic: [String: Any] = [
                "times": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLowPowerGPSSampleTimes)
        case "0200":
            // 读取密码开关
            let resultDic: [String: Any] = [
                "need": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readConnectationNeedPassword)
        case "0201":
            // 读取密码
            let password = utf8String(data, offset: 4)
            let resultDic: [String: Any] = [
                "password": password.isEmpty ? "" : password,
            ]
            return dataParserGetDataSuccess(resultDic, .readPassword)
        case "0202":
            // 读取广播超时时长
            let resultDic: [String: Any] = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readBroadcastTimeout)
        case "0203":
            // 读取Beacon模式开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBeaconStatus)
        case "0204":
            // 读取广播间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAdvInterval)
        case "0205":
            // 读取设备Tx Power
            let txPower = MKAISwiftSDKDataAdopter.fetchTxPowerValueString(content)
            return dataParserGetDataSuccess(["txPower": txPower], .readTxPower)
        case "0206":
            // 读取设备广播名称
            let deviceName = utf8String(data, offset: 5)
            let resultDic: [String: Any] = [
                "deviceName": deviceName.isEmpty ? "" : deviceName,
            ]
            return dataParserGetDataSuccess(resultDic, .readDeviceName)
        case "0300":
            // 读取数据GPS上报策略
            let mode = decimalString(content)
            let resultDic: [String: Any] = [
                "mode": mode,
            ]
            return dataParserGetDataSuccess(resultDic, .readGpsFixStrategy)
        case "0321":
            // 读取定期模式上报间隔
            let interval = decimalString(content)
            let resultDic: [String: Any] = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicModeReportInterval)
        case "0331":
            // 读取定时模式时间点
            let list = MKAISwiftSDKDataAdopter.parseTimingModeReportingTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingModeReportingTimePoint)
        case "0340":
            // 读取运动模式-运动开始事件信息开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventOnStart)
        case "0341":
            // 读取运动模式-运动开始定位开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnStart)
        case "0343":
            // 读取运动开始定位上报次数
            let number = decimalString(content)
            let resultDic: [String: Any] = [
                "number": number,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeNumberOfFixOnStart)
        case "0350":
            // 读取运动模式-运动中事件信息开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventInTrip)
        case "0351":
            // 读取运动模式-运动中定位开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixInTrip)
        case "0353":
            // 读取运动中定位间隔
            let interval = decimalString(content)
            let resultDic: [String: Any] = [
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeReportIntervalInTrip)
        case "0360":
            // 读取运动模式-运动结束事件信息开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsNotifyEventOnEnd)
        case "0361":
            // 读取运动模式-运动结束定位开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnEnd)
        case "0363":
            // 读取运动结束定位间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeReportIntervalOnEnd)
        case "0364":
            // 读取运动结束定位次数
            let number = decimalString(content)
            let resultDic: [String: Any] = [
                "number": number,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeNumberOfFixOnEnd)
        case "0365":
            // 读取运动结束判断时间
            let time = decimalString(content)
            let resultDic: [String: Any] = [
                "time": time,
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeTripEndTimeout)
        case "0370":
            // 读取运动模式-静止定位开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMotionModeEventsFixOnStationaryState)
        case "0372":
            // 读取运动禁止状态上报间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readReportIntervalOnStationary)
        case "0400":
            // 读取蓝牙扫描phy选择
            let resultDic: [String: Any] = [
                "phyType": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readScanningPHYType)
        case "0401":
            // 读取RSSI过滤规则
            let resultDic: [String: Any] = [
                "rssi": "\(MKSwiftBleSDKAdopter.signedHexTurnToInt(content))",
            ]
            return dataParserGetDataSuccess(resultDic, .readRssiFilterValue)
        case "0402":
            // 读取广播内容过滤逻辑
            let resultDic: [String: Any] = [
                "relationship": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterRelationship)
        case "0403":
            // 读取过滤设备类型开关
            let other = hexSubstring(content, 0, 2) == "01"
            let iBeacon = hexSubstring(content, 2, 2) == "01"
            let uid = hexSubstring(content, 4, 2) == "01"
            let url = hexSubstring(content, 6, 2) == "01"
            let tlm = hexSubstring(content, 8, 2) == "01"
            let bxpAcc = hexSubstring(content, 10, 2) == "01"
            let bxpTh = hexSubstring(content, 12, 2) == "01"
            let bxpTs = hexSubstring(content, 14, 2) == "01"
            let bxpDeviceInfo = hexSubstring(content, 16, 2) == "01"
            let bxpButton = hexSubstring(content, 18, 2) == "01"
            let bxpPir = hexSubstring(content, 20, 2) == "01"
            let bxpTof = hexSubstring(content, 22, 2) == "01"
            let bxpBeacon = hexSubstring(content, 24, 2) == "01"
            var nanoBeacon = false
            if content.count > 26 {
                nanoBeacon = hexSubstring(content, 26, 2) == "01"
            }

            let resultDic: [String: Any] = [
                "other": other,
                "iBeacon": iBeacon,
                "uid": uid,
                "url": url,
                "tlm": tlm,
                "bxp_acc": bxpAcc,
                "bxp_th": bxpTh,
                "bxp_ts": bxpTs,
                "bxp_deviceInfo": bxpDeviceInfo,
                "bxp_button": bxpButton,
                "bxp_pir": bxpPir,
                "bxp_tof": bxpTof,
                "bxp_beacon": bxpBeacon,
                "nanoBeacon": nanoBeacon,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterTypeStatus)
        case "0410":
            // 读取精准过滤MAC开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByMacPreciseMatch)
        case "0411":
            // 读取反向过滤MAC开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByMacReverseFilter)
        case "0412":
            // 读取MAC过滤列表
            let macList = MKAISwiftSDKDataAdopter.parseFilterMacList(content)
            let resultDic: [String: Any] = [
                "macList": macList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterMACAddressList)
        case "0418":
            // 读取精准过滤Adv Name开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByAdvNamePreciseMatch)
        case "0419":
            // 读取反向过滤Adv Name开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByAdvNameReverseFilter)
        case "0420":
            // 读取iBeacon类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconStatus)
        case "0421":
            // 读取iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMajorRange)
        case "0422":
            // 读取iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBeaconMinorRange)
        case "0423":
            // 读取iBeacon类型过滤的UUID
            let resultDic: [String: Any] = [
                "uuid": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBeaconUUID)
        case "0428":
            // 读取UID类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDStatus)
        case "0429":
            // 读取UID类型过滤的Namespace ID
            let resultDic: [String: Any] = [
                "namespaceID": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDNamespaceID)
        case "042a":
            // 读取UID类型过滤的Instance ID
            let resultDic: [String: Any] = [
                "instanceID": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByUIDInstanceID)
        case "0430":
            // 读取URL类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByURLStatus)
        case "0431":
            // 读取URL类型过滤内容
            var url = ""
            if content.count > 0 {
                url = utf8String(data, offset: 5)
            }
            let resultDic: [String: Any] = [
                "url": url.isEmpty ? "" : url,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByURLContent)
        case "0438":
            // 读取TLM类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByTLMStatus)
        case "0439":
            // 读取TLM过滤数据类型
            let version = decimalString(content)
            let resultDic: [String: Any] = [
                "version": version,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByTLMVersion)
        case "0440":
            // 读取BXP-iBeacon类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconStatus)
        case "0441":
            // 读取BXP-iBeacon类型过滤的Major范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMajorRange)
        case "0442":
            // 读取BXP-iBeacon类型过滤的Minor范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByBXPBeaconMinorRange)
        case "0443":
            // 读取BXP-iBeacon类型过滤的UUID
            let resultDic: [String: Any] = [
                "uuid": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPBeaconUUID)
        case "0450":
            // 读取BeaconX Pro-ACC设备过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPAccFilterStatus)
        case "0458":
            // 读取BeaconX Pro-T&H设备过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTHFilterStatus)
        case "0460":
            // 读取BXP-DeviceInfo类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPDeviceInfoFilterStatus)
        case "0468":
            // 读取BXP-Button过滤条件开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonFilterStatus)
        case "0469":
            // 读取BXP-Button报警过滤开关
            let singlePresse = hexSubstring(content, 0, 2) == "01"
            let doublePresse = hexSubstring(content, 2, 2) == "01"
            let longPresse = hexSubstring(content, 4, 2) == "01"
            let abnormal = hexSubstring(content, 6, 2) == "01"
            let resultDic: [String: Any] = [
                "singlePresse": singlePresse,
                "doublePresse": doublePresse,
                "longPresse": longPresse,
                "abnormal": abnormal,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonAlarmFilterStatus)
        case "0470":
            // 读取BXP-T&S TagID类型开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByBXPTagIDStatus)
        case "0471":
            // 读取BXP-T&S TagID类型精准过滤tagID开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readPreciseMatchTagIDStatus)
        case "0472":
            // 读取读取BXP-T&S TagID类型反向过滤tagID开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readReverseFilterTagIDStatus)
        case "0473":
            // 读取BXP-T&S TagID过滤规则
            let tagIDList = MKAISwiftSDKDataAdopter.parseFilterMacList(content)
            let resultDic: [String: Any] = [
                "tagIDList": tagIDList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTagIDList)
        case "0478":
            // 读取BXP-TOF设备过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTofStatus)
        case "0479":
            // 读取BXP-TOF设备过滤MFG code
            let codeList = MKAISwiftSDKDataAdopter.parseFilterMacList(content)
            let resultDic: [String: Any] = [
                "codeList": codeList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterBXPTofMfgCodeList)
        case "0480":
            // 读取PIR过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirStatus)
        case "0481":
            // 读取PIR设备过滤sensor_detection_status
            let status = decimalString(content)
            let resultDic: [String: Any] = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDetectionStatus)
        case "0482":
            // 读取PIR设备过滤sensor_sensitivity
            let sensitivity = decimalString(content)
            let resultDic: [String: Any] = [
                "sensitivity": sensitivity,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirSensorSensitivity)
        case "0483":
            // 读取PIR设备过滤door_status
            let status = decimalString(content)
            let resultDic: [String: Any] = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDoorStatus)
        case "0484":
            // 读取PIR设备过滤delay_response_status
            let status = decimalString(content)
            let resultDic: [String: Any] = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByPirDelayResponseStatus)
        case "0485":
            // 读取PIR设备Major过滤范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByPirMajorRange)
        case "0486":
            // 读取PIR设备Minor过滤范围
            return dataParserGetDataSuccess(minMaxValues(content), .readFilterByPirMinorRange)
        case "0490":
            // 读取NanoBeaconInfo类型过滤开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByNanoBeaconStatus)
        case "0491":
            // 读取NanoBeaconInfo类型过滤ADV TYPE
            let type = decimalString(content)
            let resultDic: [String: Any] = [
                "type": type,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByNanoBeaconAdvType)
        case "0492":
            // 读取NanoBeaconInfo类型过滤Trigger Status
            let status = decimalString(content)
            let resultDic: [String: Any] = [
                "status": status,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByNanoBeaconTriggerStatus)
        case "04f8":
            // 读取Other过滤条件开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherStatus)
        case "04f9":
            // 读取Other过滤条件的逻辑关系
            let relationship = MKAISwiftSDKDataAdopter.parseOtherRelationship(content)
            let resultDic: [String: Any] = [
                "relationship": relationship,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherRelationship)
        case "04fa":
            // 读取Other的过滤条件列表
            let conditionList = MKAISwiftSDKDataAdopter.parseOtherFilterConditionList(content)
            let resultDic: [String: Any] = [
                "conditionList": conditionList,
            ]
            return dataParserGetDataSuccess(resultDic, .readFilterByOtherConditions)
        case "0500":
            // 读取LoRaWAN网络状态
            let resultDic: [String: Any] = [
                "status": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNetworkStatus)
        case "0501":
            // 读取LoRaWAN频段
            let resultDic: [String: Any] = [
                "region": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanRegion)
        case "0502":
            // 读取LoRaWAN入网类型
            let resultDic: [String: Any] = [
                "modem": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanModem)
        case "0503":
            // 读取LoRaWAN DEVEUI
            let resultDic: [String: Any] = [
                "devEUI": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDEVEUI)
        case "0504":
            // 读取LoRaWAN APPEUI
            let resultDic: [String: Any] = [
                "appEUI": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPEUI)
        case "0505":
            // 读取LoRaWAN APPKEY
            let resultDic: [String: Any] = [
                "appKey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPKEY)
        case "0506":
            // 读取LoRaWAN DEVADDR
            let resultDic: [String: Any] = [
                "devAddr": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDEVADDR)
        case "0507":
            // 读取LoRaWAN APPSKEY
            let resultDic: [String: Any] = [
                "appSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanAPPSKEY)
        case "0508":
            // 读取LoRaWAN nwkSkey
            let resultDic: [String: Any] = [
                "nwkSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNWKSKEY)
        case "0509":
            // 读取LoRaWAN ClassType
            let resultDic: [String: Any] = [
                "classType": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanClassType)
        case "050a":
            // 读取ADR_ACK_LIMIT
            let resultDic: [String: Any] = [
                "value": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanADRACKLimit)
        case "050b":
            // 读取ADR_ACK_DELAY
            let resultDic: [String: Any] = [
                "value": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanADRACKDelay)
        case "0520":
            // 读取LoRaWAN CH
            let resultDic: [String: Any] = [
                "CHL": decimalString(content, 0, 2),
                "CHH": decimalString(content, 2, 2),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanCH)
        case "0521":
            // 读取LoRaWAN DR
            let resultDic: [String: Any] = [
                "DR": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDR)
        case "0522":
            // 读取LoRaWAN 数据发送策略
            let isOn = hexSubstring(content, 0, 2) == "01"
            let transmissions = decimalString(content, 2, 2)
            let DRL = decimalString(content, 4, 2)
            let DRH = decimalString(content, 6, 2)
            let resultDic: [String: Any] = [
                "isOn": isOn,
                "transmissions": transmissions,
                "DRL": DRL,
                "DRH": DRH,
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanUplinkStrategy)
        case "0523":
            // 读取LoRaWAN duty cycle
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDutyCycleStatus)
        case "0530":
            // 读取组播开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readMulticaseGroupStatus)
        case "0531":
            // 读取组播地址
            let resultDic: [String: Any] = [
                "mcAddr": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readMcAddr)
        case "0532":
            // 读取组播 APPSKEY
            let resultDic: [String: Any] = [
                "appSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readMcAppSkey)
        case "0533":
            // 读取组播 nwkSkey
            let resultDic: [String: Any] = [
                "nwkSkey": content,
            ]
            return dataParserGetDataSuccess(resultDic, .readMcNwkSkey)
        case "0540":
            // 读取LoRaWAN devtime指令同步间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanDevTimeSyncInterval)
        case "0541":
            // 读取LoRaWAN LinkCheckReq指令间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readLorawanNetworkCheckInterval)
        case "0550":
            // 读取设备信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readDeviceInfoMessageType)
        case "0551":
            // 读取心跳包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readHeartbeatMessageType)
        case "0552":
            // 读取低电信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readLowPowerMessageType)
        case "0554":
            // 读取事件信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readEventMessageType)
        case "0555":
            // 读取定位数据包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readPositioningPayloadData)
        case "055b":
            // 读取极限定位数据包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readGPSLimitPayloadData)
        case "055c":
            // 读读取beacon信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readBeaconMessageType)
        case "055e":
            // 读取报警信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readAlarmMessageType)
        case "055f":
            // 读取网关信息包上行配置
            return dataParserGetDataSuccess(payloadData(content), .readGatewayMessageType)
        case "0650":
            // 读取温湿度采样开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readTHFunctionStatus)
        case "0651":
            // 读取温湿度采样间隔
            let resultDic: [String: Any] = [
                "sampleRate": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTHSampleRate)
        case "0701":
            // 读取扫描上报策略
            let resultDic: [String: Any] = [
                "strategy": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readScanReportStrategies)
        case "0702":
            // 读取重复过滤规则
            let resultDic: [String: Any] = [
                "filter": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readDuplicateDataFilter)
        case "0703":
            // 读取扫描数据保留策略
            let resultDic: [String: Any] = [
                "strategy": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readDataRetentionStrategy)
        case "0704":
            // 读取扫描数据最大上报长度
            let resultDic: [String: Any] = [
                "level": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readReportDataMaxLength)
        case "0705":
            // 读取BXP设备可单独上报广播报
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPUploadBroadcast)
        case "0706":
            // 读取报警数据重复数据过滤规则
            let resultDic: [String: Any] = [
                "filter": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAlarmDuplicateDataFilter)
        case "0707":
            // 读取报警数据重复数据判定周期
            let resultDic: [String: Any] = [
                "cycle": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readAlarmDuplicateDataCycle)
        case "0708":
            // 读取报警功能开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readAlarmSwitchStatus)
        case "0710":
            // 读取定时扫描&立即上报扫描时长
            let resultDic: [String: Any] = [
                "duration": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingScanImmediatelyReportDuration)
        case "0711":
            // 读取定时扫描&立即上报定时扫描时间
            let list = MKAISwiftSDKDataAdopter.parseScanTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingScanImmediatelyReportTimePoint)
        case "0718":
            // 读取定期扫描&立即上报扫描参数
            let duration = decimalString(content, 0, 4)
            let interval = decimalString(content, 4, 4)
            let resultDic: [String: Any] = [
                "duration": duration,
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicScanImmediatelyReportParams)
        case "0720":
            // 读取扫描常开&定期上报上报间隔
            let resultDic: [String: Any] = [
                "interval": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readScanAlwaysOnPeriodicReportInterval)
        case "0728":
            // 读取定期扫描&立即上报扫描参数
            let scanDuration = decimalString(content, 0, 4)
            let scanInterval = decimalString(content, 4, 4)
            let reportInterval = decimalString(content, 8, 4)
            let resultDic: [String: Any] = [
                "scanDuration": scanDuration,
                "scanInterval": scanInterval,
                "reportInterval": reportInterval,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicScanPeriodicReportParams)
        case "0730":
            // 读取扫描常开&定时上报定时上报时间
            let list = MKAISwiftSDKDataAdopter.parseScanTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readScanAlwaysOnTimingReportTimePoint)
        case "0738":
            // 读取定时扫描&定时上报扫描时长
            let resultDic: [String: Any] = [
                "duration": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingScanTimingReportDuration)
        case "0739":
            // 读取定时扫描&定时上报定时扫描时间
            let list = MKAISwiftSDKDataAdopter.parseScanTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingScanTimingReportScanTimePoint)
        case "073a":
            // 读取定时扫描&定时上报定时上报时间
            let list = MKAISwiftSDKDataAdopter.parseScanTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readTimingScanTimingReportReportTimePoint)
        case "0740":
            // 读取定期扫描&定时上报扫描参数
            let duration = decimalString(content, 0, 4)
            let interval = decimalString(content, 4, 4)
            let resultDic: [String: Any] = [
                "duration": duration,
                "interval": interval,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicScanTimingReportParams)
        case "0741":
            // 读取定期扫描&定时上报定时上报时间
            let list = MKAISwiftSDKDataAdopter.parseScanTimePoint(content)
            let resultDic: [String: Any] = [
                "pointList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readPeriodicScanTimingReportReportTimePoint)
        case "0750":
            // 读取iBeacon上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let uuid = binaryBit(binaryLow, 4)
            let major = binaryBit(binaryLow, 3)
            let minor = binaryBit(binaryLow, 2)
            let measured = binaryBit(binaryLow, 1)
            let advertising = binaryBit(binaryLow, 0)
            let response = binaryBit(binaryHigh, 7)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "uuid": uuid,
                "major": major,
                "minor": minor,
                "measured": measured,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBeaconContent)
        case "0751":
            // 读取UID上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)

            let macAddress = binaryBit(binary, 7)
            let rssi = binaryBit(binary, 6)
            let timestamp = binaryBit(binary, 5)
            let measured = binaryBit(binary, 4)
            let namespaceID = binaryBit(binary, 3)
            let instanceID = binaryBit(binary, 2)
            let advertising = binaryBit(binary, 1)
            let response = binaryBit(binary, 0)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "namespaceID": namespaceID,
                "instanceID": instanceID,
                "measured": measured,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readUIDContent)
        case "0752":
            // 读取URL上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(content)

            let macAddress = binaryBit(binary, 7)
            let rssi = binaryBit(binary, 6)
            let timestamp = binaryBit(binary, 5)
            let measured = binaryBit(binary, 4)
            let url = binaryBit(binary, 3)
            let advertising = binaryBit(binary, 2)
            let response = binaryBit(binary, 1)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "url": url,
                "measured": measured,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readURLContent)
        case "0753":
            // 读取TLM上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let version = binaryBit(binaryLow, 4)
            let battery = binaryBit(binaryLow, 3)
            let temperature = binaryBit(binaryLow, 2)
            let ADV_CNT = binaryBit(binaryLow, 1)
            let SEC_CNT = binaryBit(binaryLow, 0)

            let advertising = binaryBit(binaryHigh, 7)
            let response = binaryBit(binaryHigh, 6)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "version": version,
                "battery": battery,
                "temperature": temperature,
                "ADV_CNT": ADV_CNT,
                "SEC_CNT": SEC_CNT,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readTLMContent)
        case "0754":
            // 读取BXP-ACC上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let txPower = binaryBit(binaryLow, 4)
            let rangingData = binaryBit(binaryLow, 3)
            let advInterval = binaryBit(binaryLow, 2)
            let battery = binaryBit(binaryLow, 1)
            let sampleRate = binaryBit(binaryLow, 0)

            let fullScale = binaryBit(binaryHigh, 7)
            let motionThreshold = binaryBit(binaryHigh, 6)
            let axisData = binaryBit(binaryHigh, 5)
            let advertising = binaryBit(binaryHigh, 4)
            let response = binaryBit(binaryHigh, 3)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "txPower": txPower,
                "rangingData": rangingData,
                "advInterval": advInterval,
                "battery": battery,
                "sampleRate": sampleRate,
                "fullScale": fullScale,
                "motionThreshold": motionThreshold,
                "axisData": axisData,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPACCContent)
        case "0755":
            // 读取BXP-ACC上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let txPower = binaryBit(binaryLow, 4)
            let rangingData = binaryBit(binaryLow, 3)
            let advInterval = binaryBit(binaryLow, 2)
            let battery = binaryBit(binaryLow, 1)
            let temperature = binaryBit(binaryLow, 0)

            let humidity = binaryBit(binaryHigh, 7)
            let advertising = binaryBit(binaryHigh, 6)
            let response = binaryBit(binaryHigh, 5)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "txPower": txPower,
                "rangingData": rangingData,
                "advInterval": advInterval,
                "battery": battery,
                "temperature": temperature,
                "humidity": humidity,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTHContent)
        case "0756":
            // 读取BXP-Device Info上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let txPower = binaryBit(binaryLow, 4)
            let rangingData = binaryBit(binaryLow, 3)
            let advInterval = binaryBit(binaryLow, 2)
            let battery = binaryBit(binaryLow, 1)
            let deviceProperty = binaryBit(binaryLow, 0)

            let switchStatus = binaryBit(binaryHigh, 7)
            let firmwareVersion = binaryBit(binaryHigh, 6)
            let deviceName = binaryBit(binaryHigh, 5)
            let advertising = binaryBit(binaryHigh, 4)
            let response = binaryBit(binaryHigh, 3)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "txPower": txPower,
                "rangingData": rangingData,
                "advInterval": advInterval,
                "battery": battery,
                "deviceProperty": deviceProperty,
                "switchStatus": switchStatus,
                "firmwareVersion": firmwareVersion,
                "deviceName": deviceName,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPDeviceInfoContent)
        case "0757":
            // 读取BXP-Tag上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let sensorStatus = binaryBit(binaryLow, 4)
            let hallCount = binaryBit(binaryLow, 3)
            let motionCount = binaryBit(binaryLow, 2)
            let axisData = binaryBit(binaryLow, 1)
            let temperature = binaryBit(binaryLow, 0)

            let humidity = binaryBit(binaryHigh, 7)
            let battery = binaryBit(binaryHigh, 6)
            let tagID = binaryBit(binaryHigh, 5)
            let deviceName = binaryBit(binaryHigh, 4)
            let advertising = binaryBit(binaryHigh, 3)
            let response = binaryBit(binaryHigh, 2)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "sensorStatus": sensorStatus,
                "hallCount": hallCount,
                "motionCount": motionCount,
                "axisData": axisData,
                "temperature": temperature,
                "humidity": humidity,
                "battery": battery,
                "tagID": tagID,
                "deviceName": deviceName,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTagContent)
        case "0759":
            // 读取BXP-Tof上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let mfg = binaryBit(binaryLow, 4)
            let beacon = binaryBit(binaryLow, 3)
            let battery = binaryBit(binaryLow, 2)
            let ranging = binaryBit(binaryLow, 1)
            let user = binaryBit(binaryLow, 0)

            let subType = binaryBit(binaryHigh, 7)
            let deviceName = binaryBit(binaryHigh, 6)
            let advertising = binaryBit(binaryHigh, 5)
            let response = binaryBit(binaryHigh, 4)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "mfg": mfg,
                "beacon": beacon,
                "battery": battery,
                "ranging": ranging,
                "user": user,
                "subType": subType,
                "deviceName": deviceName,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPTofContent)
        case "075a":
            // 读取BXP-Pir上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let pirDelayResponse = binaryBit(binaryLow, 4)
            let doorStatus = binaryBit(binaryLow, 3)
            let sensorSensitivity = binaryBit(binaryLow, 2)
            let sensorDetection = binaryBit(binaryLow, 1)
            let battery = binaryBit(binaryLow, 0)

            let major = binaryBit(binaryHigh, 7)
            let minor = binaryBit(binaryHigh, 6)
            let rssi1m = binaryBit(binaryHigh, 5)
            let deviceName = binaryBit(binaryHigh, 4)
            let advertising = binaryBit(binaryHigh, 3)
            let response = binaryBit(binaryHigh, 2)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "pirDelayResponse": pirDelayResponse,
                "doorStatus": doorStatus,
                "sensorSensitivity": sensorSensitivity,
                "sensorDetection": sensorDetection,
                "battery": battery,
                "major": major,
                "minor": minor,
                "rssi1m": rssi1m,
                "deviceName": deviceName,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPPirContent)
        case "075b":
            // 读取BXP-iBeacon上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let uuid = binaryBit(binaryLow, 4)
            let major = binaryBit(binaryLow, 3)
            let minor = binaryBit(binaryLow, 2)
            let measured = binaryBit(binaryLow, 1)
            let txPower = binaryBit(binaryLow, 0)

            let advInterval = binaryBit(binaryHigh, 7)
            let advertising = binaryBit(binaryHigh, 6)
            let response = binaryBit(binaryHigh, 5)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "uuid": uuid,
                "major": major,
                "minor": minor,
                "measured": measured,
                "txPower": txPower,
                "advInterval": advInterval,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPBeaconContent)
        case "075c":
            // 读取BXP-Button上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryCenter = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 4, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let frameType = binaryBit(binaryLow, 4)
            let statusFlag = binaryBit(binaryLow, 3)
            let triggerCount = binaryBit(binaryLow, 2)
            let deviceID = binaryBit(binaryLow, 1)
            let firmwareType = binaryBit(binaryLow, 0)

            let deviceName = binaryBit(binaryCenter, 7)
            let fullScale = binaryBit(binaryCenter, 6)
            let motionThreshold = binaryBit(binaryCenter, 5)
            let axisData = binaryBit(binaryCenter, 4)
            let temperature = binaryBit(binaryCenter, 3)
            let rangingData = binaryBit(binaryCenter, 2)
            let battery = binaryBit(binaryCenter, 1)
            let txPower = binaryBit(binaryCenter, 0)

            let advertising = binaryBit(binaryHigh, 7)
            let response = binaryBit(binaryHigh, 6)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "firmwareType": firmwareType,
                "statusFlag": statusFlag,
                "triggerCount": triggerCount,
                "deviceID": deviceID,
                "frameType": frameType,
                "deviceName": deviceName,
                "fullScale": fullScale,
                "motionThreshold": motionThreshold,
                "axisData": axisData,
                "temperature": temperature,
                "rangingData": rangingData,
                "battery": battery,
                "txPower": txPower,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readBXPButtonContent)
        case "075d":
            // 读取NanoBeacon上报内容
            let binaryHigh = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))
            let binaryLow = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 2, 2))

            let macAddress = binaryBit(binaryLow, 7)
            let rssi = binaryBit(binaryLow, 6)
            let timestamp = binaryBit(binaryLow, 5)
            let mfgID = binaryBit(binaryLow, 4)
            let advType = binaryBit(binaryLow, 3)
            let voltage = binaryBit(binaryLow, 2)
            let temperature = binaryBit(binaryLow, 1)
            let secCnt = binaryBit(binaryLow, 0)

            let triggerStatus = binaryBit(binaryHigh, 7)
            let advertising = binaryBit(binaryHigh, 6)

            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "mfgID": mfgID,
                "advType": advType,
                "voltage": voltage,
                "temperature": temperature,
                "secCnt": secCnt,
                "triggerStatus": triggerStatus,
                "advertising": advertising,
            ]
            return dataParserGetDataSuccess(resultDic, .readNanoBeaconContent)
        case "0770":
            // 读取Other Type Content上报内容
            let binary = MKSwiftBleSDKAdopter.binaryByhex(hexSubstring(content, 0, 2))

            let macAddress = binaryBit(binary, 7)
            let rssi = binaryBit(binary, 6)
            let timestamp = binaryBit(binary, 5)
            let advertising = binaryBit(binary, 4)
            let response = binaryBit(binary, 3)

            let contentValue = decimalValue(content)
            let resultDic: [String: Any] = [
                "macAddress": macAddress,
                "rssi": rssi,
                "timestamp": timestamp,
                "advertising": advertising,
                "response": response,
                "content": contentValue,
            ]
            return dataParserGetDataSuccess(resultDic, .readOtherTypeContent)
        case "0771":
            // 读取Other Type 数据块上报内容
            let list = MKAISwiftSDKDataAdopter.parseOtherBlockOptionList(content)
            let resultDic: [String: Any] = [
                "optionList": list,
            ]
            return dataParserGetDataSuccess(resultDic, .readOtherBlockOptions)
        case "0801":
            // 读取GPS极限上传开关
            let resultDic: [String: Any] = [
                "isOn": content == "01",
            ]
            return dataParserGetDataSuccess(resultDic, .readGpsExtremeMode)
        case "0830":
            // 读取GPS定位超时时间
            let resultDic: [String: Any] = [
                "timeout": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readGPSFixPositioningTimeout)
        case "0831":
            // 读取GPS定位PDOP
            let resultDic: [String: Any] = [
                "pdop": decimalString(content),
            ]
            return dataParserGetDataSuccess(resultDic, .readGPSFixPDOP)
        default:
            return dataParserGetDataSuccess([:], .default)
        }
    }

    /// 解析配置指令的返回数据
    private static func parseCustomConfigData(_ content: String, cmd: String) -> [String: Any] {
        let success = (content == "01")

        switch cmd {
        case "0000":
            // 关机
            return dataParserGetDataSuccess(["success": success], .powerOff)
        case "0001":
            // 设备重启
            return dataParserGetDataSuccess(["success": success], .restartDevice)
        case "0002":
            // 恢复出厂设置
            return dataParserGetDataSuccess(["success": success], .factoryReset)
        case "0020":
            // 配置时间
            return dataParserGetDataSuccess(["success": success], .configDeviceTime)
        case "0021":
            // 配置时区
            return dataParserGetDataSuccess(["success": success], .configTimeZone)
        case "0022":
            // 配置心跳间隔
            return dataParserGetDataSuccess(["success": success], .configHeartbeatInterval)
        case "0023":
            // 配置指示灯开关
            return dataParserGetDataSuccess(["success": success], .configIndicatorSettings)
        case "0024":
            // 配置磁铁开机方式选择
            return dataParserGetDataSuccess(["success": success], .configMagnetTurnOnMethod)
        case "0025":
            // 配置按键关机功能开关
            return dataParserGetDataSuccess(["success": success], .configTurnOffDeviceByButtonStatus)
        case "0026":
            // 配置关机信息包开关
            return dataParserGetDataSuccess(["success": success], .configShutDownPayloadStatus)
        case "0028":
            // 配置三轴唤醒条件
            return dataParserGetDataSuccess(["success": success], .configThreeAxisWakeupConditions)
        case "0029":
            // 配置运动检测判断
            return dataParserGetDataSuccess(["success": success], .configThreeAxisMotionParameters)
        case "002a":
            // 配置断电续传功能
            return dataParserGetDataSuccess(["success": success], .configContinuityTransferFunctionStatus)
        case "0100":
            // 清除电池电量数据
            return dataParserGetDataSuccess(["success": success], .batteryReset)
        case "0104":
            // 配置低电百分比
            return dataParserGetDataSuccess(["success": success], .configLowPowerPrompt)
        case "0106":
            // 配置低电触发心跳开关状态
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadStatus)
        case "0107":
            // 配置低电状态下低电信息包上报间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadInterval)
        case "0108":
            // 配置充电自动开机功能
            return dataParserGetDataSuccess(["success": success], .configAutoPowerOnAfterCharging)
        case "010a":
            // 配置LoRa低电判断条件:低电电压值
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaVoltageThreshold)
        case "010b":
            // 配置LoRa低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaMinSampleInterval)
        case "010c":
            // 配置LoRa低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["success": success], .configLowPowerLoRaSampleTimes)
        case "010e":
            // 配置GPS低电判断条件:低电电压值
            return dataParserGetDataSuccess(["success": success], .configLowPowerGPSVoltageThreshold)
        case "010f":
            // 配置GPS低电判断条件:最小采样间隔
            return dataParserGetDataSuccess(["success": success], .configLowPowerGPSMinSampleInterval)
        case "0110":
            // 配置GPS低电判断条件:连续采样次数
            return dataParserGetDataSuccess(["success": success], .configLowPowerGPSSampleTimes)
        case "0200":
            // 配置蓝牙连接密码开关
            return dataParserGetDataSuccess(["success": success], .configNeedPassword)
        case "0201":
            // 配置蓝牙连接密码
            return dataParserGetDataSuccess(["success": success], .configPassword)
        case "0202":
            // 配置广播超时时长
            return dataParserGetDataSuccess(["success": success], .configBroadcastTimeout)
        case "0203":
            // 配置Beacon模式开关
            return dataParserGetDataSuccess(["success": success], .configBeaconStatus)
        case "0204":
            // 配置广播间隔
            return dataParserGetDataSuccess(["success": success], .configAdvInterval)
        case "0205":
            // 配置Tx Power
            return dataParserGetDataSuccess(["success": success], .configTxPower)
        case "0206":
            // 配置广播名称
            return dataParserGetDataSuccess(["success": success], .configDeviceName)
        case "0300":
            // GPS上报策略
            return dataParserGetDataSuccess(["success": success], .configGpsFixStrategy)
        case "0321":
            // 设置定期模式上报间隔
            return dataParserGetDataSuccess(["success": success], .configPeriodicModeReportInterval)
        case "0331":
            // 设置定时模式时间点
            return dataParserGetDataSuccess(["success": success], .configTimingModeReportingTimePoint)
        case "0340":
            // 配置运动模式-运动开始事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventOnStart)
        case "0341":
            // 配置运动模式-运动开始定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnStart)
        case "0343":
            // 设置运动开始定位上报次数
            return dataParserGetDataSuccess(["success": success], .configMotionModeNumberOfFixOnStart)
        case "0350":
            // 配置运动模式-运动中事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventInTrip)
        case "0351":
            // 配置运动模式-运动中定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixInTrip)
        case "0353":
            // 设置运动中定位间隔
            return dataParserGetDataSuccess(["success": success], .configMotionModeReportIntervalInTrip)
        case "0360":
            // 配置运动模式-运动结束事件信息开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsNotifyEventOnEnd)
        case "0361":
            // 配置运动模式-运动结束定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnEnd)
        case "0363":
            // 设置运动结束定位间隔
            return dataParserGetDataSuccess(["success": success], .configMotionModeReportIntervalOnEnd)
        case "0364":
            // 设置运动结束定位次数
            return dataParserGetDataSuccess(["success": success], .configMotionModeNumberOfFixOnEnd)
        case "0365":
            // 设置运动结束判断时间
            return dataParserGetDataSuccess(["success": success], .configMotionModeTripEndTimeout)
        case "0370":
            // 配置运动模式-静止定位开关
            return dataParserGetDataSuccess(["success": success], .configMotionModeEventsFixOnStationaryState)
        case "0372":
            // 配置运动禁止状态上报间隔
            return dataParserGetDataSuccess(["success": success], .configReportIntervalOnStationary)
        case "0400":
            // 配置扫描PHY过滤
            return dataParserGetDataSuccess(["success": success], .configScanningPHYType)
        case "0401":
            // 配置rssi过滤规则
            return dataParserGetDataSuccess(["success": success], .configRssiFilterValue)
        case "0402":
            // 配置广播内容过滤逻辑
            return dataParserGetDataSuccess(["success": success], .configFilterRelationship)
        case "0410":
            // 配置精准过滤MAC开关
            return dataParserGetDataSuccess(["success": success], .configFilterByMacPreciseMatch)
        case "0411":
            // 配置反向过滤MAC开关
            return dataParserGetDataSuccess(["success": success], .configFilterByMacReverseFilter)
        case "0412":
            // 配置MAC过滤规则
            return dataParserGetDataSuccess(["success": success], .configFilterMACAddressList)
        case "0418":
            // 配置精准过滤Adv Name开关
            return dataParserGetDataSuccess(["success": success], .configFilterByAdvNamePreciseMatch)
        case "0419":
            // 配置反向过滤Adv Name开关
            return dataParserGetDataSuccess(["success": success], .configFilterByAdvNameReverseFilter)
        case "0420":
            // 配置iBeacon类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconStatus)
        case "0421":
            // 配置iBeacon类型过滤Major范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconMajor)
        case "0422":
            // 配置iBeacon类型过滤Minor范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconMinor)
        case "0423":
            // 配置iBeacon类型过滤UUID
            return dataParserGetDataSuccess(["success": success], .configFilterByBeaconUUID)
        case "0428":
            // 配置UID类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDStatus)
        case "0429":
            // 配置UID类型过滤Namespace ID.
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDNamespaceID)
        case "042a":
            // 配置UID类型过滤Instace ID.
            return dataParserGetDataSuccess(["success": success], .configFilterByUIDInstanceID)
        case "0430":
            // 配置URL类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByURLStatus)
        case "0431":
            // 配置URL类型过滤的内容
            return dataParserGetDataSuccess(["success": success], .configFilterByURLContent)
        case "0438":
            // 配置TLM类型开关
            return dataParserGetDataSuccess(["success": success], .configFilterByTLMStatus)
        case "0439":
            // 配置TLM过滤数据类型
            return dataParserGetDataSuccess(["success": success], .configFilterByTLMVersion)
        case "0440":
            // 配置BXP-iBeacon类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconStatus)
        case "0441":
            // 配置BXP-iBeacon类型过滤Major范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconMajor)
        case "0442":
            // 配置BXP-iBeacon类型过滤Minor范围
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconMinor)
        case "0443":
            // 配置BXP-iBeacon类型过滤UUID
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPBeaconUUID)
        case "0450":
            // 配置BeaconX Pro-ACC设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configBXPAccFilterStatus)
        case "0458":
            // 配置BeaconX Pro-TH设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configBXPTHFilterStatus)
        case "0460":
            // 配置BXP-DeviceInfo过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPDeviceInfoStatus)
        case "0468":
            // 配置BXP-Button过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPButtonStatus)
        case "0469":
            // 配置BXP-Button类型过滤内容
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPButtonAlarmStatus)
        case "0470":
            // 配置BXP-T&S TagID类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByBXPTagIDStatus)
        case "0471":
            // 配置BXP-T&S TagID类型精准过滤Tag-ID开关
            return dataParserGetDataSuccess(["success": success], .configPreciseMatchTagIDStatus)
        case "0472":
            // 配置BXP-T&S TagID类型反向过滤Tag-ID开关
            return dataParserGetDataSuccess(["success": success], .configReverseFilterTagIDStatus)
        case "0473":
            // 配置BXP-T&S TagID过滤规则
            return dataParserGetDataSuccess(["success": success], .configFilterBXPTagIDList)
        case "0478":
            // 配置BXP-TOF设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByTofStatus)
        case "0479":
            // 配置BXP-TOF设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterBXPTofList)
        case "0480":
            // 配置PIR设备过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByPirStatus)
        case "0481":
            // 配置PIR设备过滤sensor_detection_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDetectionStatus)
        case "0482":
            // 配置PIR设备过滤sensor_sensitivity
            return dataParserGetDataSuccess(["success": success], .configFilterByPirSensorSensitivity)
        case "0483":
            // 配置PIR设备过滤door_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDoorStatus)
        case "0484":
            // 配置PIR设备过滤delay_response_status
            return dataParserGetDataSuccess(["success": success], .configFilterByPirDelayResponseStatus)
        case "0485":
            // 配置PIR设备Major过滤范围
            return dataParserGetDataSuccess(["success": success], .configFilterByPirMajor)
        case "0486":
            // 配置PIR设备Minor过滤范围
            return dataParserGetDataSuccess(["success": success], .configFilterByPirMinor)
        case "0490":
            // 配置NanoBeaconInfo类型过滤开关
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconStatus)
        case "0491":
            // 配置NanoBeaconInfo类型过滤ADV TYPE
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconAdvType)
        case "0492":
            // 配置NanoBeaconInfo类型过滤Trigger Status
            return dataParserGetDataSuccess(["success": success], .configFilterByNanoBeaconTriggerStatus)
        case "04f8":
            // 配置Other过滤关系开关
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherStatus)
        case "04f9":
            // 配置Other过滤条件逻辑关系
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherRelationship)
        case "04fa":
            // 配置Other过滤条件列表
            return dataParserGetDataSuccess(["success": success], .configFilterByOtherConditions)
        case "0501":
            // 配置LoRaWAN频段
            return dataParserGetDataSuccess(["success": success], .configRegion)
        case "0502":
            // 配置LoRaWAN入网类型
            return dataParserGetDataSuccess(["success": success], .configModem)
        case "0503":
            // 配置LoRaWAN DEVEUI
            return dataParserGetDataSuccess(["success": success], .configDEVEUI)
        case "0504":
            // 配置LoRaWAN APPEUI
            return dataParserGetDataSuccess(["success": success], .configAPPEUI)
        case "0505":
            // 配置LoRaWAN APPKEY
            return dataParserGetDataSuccess(["success": success], .configAPPKEY)
        case "0506":
            // 配置LoRaWAN DEVADDR
            return dataParserGetDataSuccess(["success": success], .configDEVADDR)
        case "0507":
            // 配置LoRaWAN APPSKEY
            return dataParserGetDataSuccess(["success": success], .configAPPSKEY)
        case "0508":
            // 配置LoRaWAN nwkSkey
            return dataParserGetDataSuccess(["success": success], .configNWKSKEY)
        case "0509":
            // 配置LoRaWAN ClassType
            return dataParserGetDataSuccess(["success": success], .configClassType)
        case "050a":
            // 配置ADR_ACK_LIMIT
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKLimit)
        case "050b":
            // 配置ADR_ACK_DELAY
            return dataParserGetDataSuccess(["success": success], .configLorawanADRACKDelay)
        case "0520":
            // 配置LoRaWAN CH
            return dataParserGetDataSuccess(["success": success], .configCHValue)
        case "0521":
            // 配置LoRaWAN DR
            return dataParserGetDataSuccess(["success": success], .configDRValue)
        case "0522":
            // 配置LoRaWAN 数据发送策略
            return dataParserGetDataSuccess(["success": success], .configUplinkStrategy)
        case "0523":
            // 配置LoRaWAN duty cycle
            return dataParserGetDataSuccess(["success": success], .configDutyCycleStatus)
        case "0530":
            // 配置组播开关
            return dataParserGetDataSuccess(["success": success], .configMulticaseGroupStatus)
        case "0531":
            // 配置组播地址
            return dataParserGetDataSuccess(["success": success], .configMcADDR)
        case "0532":
            // 配置组播APPSKEY
            return dataParserGetDataSuccess(["success": success], .configMcAPPSKEY)
        case "0533":
            // 配置组播NWKSKEY
            return dataParserGetDataSuccess(["success": success], .configMcNWKSKEY)
        case "0540":
            // 配置LoRaWAN devtime指令同步间隔
            return dataParserGetDataSuccess(["success": success], .configTimeSyncInterval)
        case "0541":
            // 配置LoRaWAN LinkCheckReq指令间隔
            return dataParserGetDataSuccess(["success": success], .configNetworkCheckInterval)
        case "0550":
            // 配置设备信息包上行参数
            return dataParserGetDataSuccess(["success": success], .configDeviceInfoPayloadType)
        case "0551":
            // 配置心跳包上行参数
            return dataParserGetDataSuccess(["success": success], .configHeartbeatPayloadType)
        case "0552":
            // 配置低电信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configLowPowerPayloadType)
        case "0554":
            // 配置事件信息包上行参数
            return dataParserGetDataSuccess(["success": success], .configEventPayloadType)
        case "0555":
            // 配置定位数据包上行配置
            return dataParserGetDataSuccess(["success": success], .configPositioningPayloadType)
        case "055b":
            // 配置极限定位数据包上行配置
            return dataParserGetDataSuccess(["success": success], .configGPSLimitPayloadType)
        case "055c":
            // 配置beacon信息包上行参数
            return dataParserGetDataSuccess(["success": success], .configBeaconPayloadType)
        case "055e":
            // 配置报警信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configAlarmPayloadType)
        case "055f":
            // 配置网关信息包上行配置
            return dataParserGetDataSuccess(["success": success], .configGatewayPayloadType)
        case "0650":
            // 配置温湿度采样开关
            return dataParserGetDataSuccess(["success": success], .configTHFunctionStatus)
        case "0651":
            // 配置温湿度采样频率
            return dataParserGetDataSuccess(["success": success], .configTHSampleRate)
        case "0701":
            // 配置扫描上报策略
            return dataParserGetDataSuccess(["success": success], .configScanReportStrategy)
        case "0702":
            // 配置重复数据过滤规则
            return dataParserGetDataSuccess(["success": success], .configDuplicateDataFilter)
        case "0703":
            // 配置扫描数据保留策略
            return dataParserGetDataSuccess(["success": success], .configDataRetentionStrategy)
        case "0704":
            // 配置扫描数据最大上报长度
            return dataParserGetDataSuccess(["success": success], .configReportDataMaxLength)
        case "0705":
            // 配置BXP设备可单独上报广播包
            return dataParserGetDataSuccess(["success": success], .configBXPUploadBroadcastStatus)
        case "0706":
            // 配置报警数据重复数据过滤规则
            return dataParserGetDataSuccess(["success": success], .configAlarmDuplicateDataFilter)
        case "0707":
            // 配置报警数据重复数据判定周期
            return dataParserGetDataSuccess(["success": success], .configAlarmDuplicateDataCycle)
        case "0708":
            // 配置报警功能开关
            return dataParserGetDataSuccess(["success": success], .configAlarmSwitchStatus)
        case "0710":
            // 配置定时扫描&立即上报扫描时长
            return dataParserGetDataSuccess(["success": success], .configTimingScanImmediatelyReportDuration)
        case "0711":
            // 配置定时扫描&立即上报定时扫描时间
            return dataParserGetDataSuccess(["success": success], .configTimingScanImmediatelyReportTimePoint)
        case "0718":
            // 配置定期扫描&立即上报定时扫描时间
            return dataParserGetDataSuccess(["success": success], .configPeriodicScanImmediatelyReportParams)
        case "0720":
            // 配置读取扫描常开&定期上报上报间隔
            return dataParserGetDataSuccess(["success": success], .configScanAlwaysOnPeriodicReportInterval)
        case "0728":
            // 配置定期扫描定期上报扫描参数
            return dataParserGetDataSuccess(["success": success], .configPeriodicScanPeriodicReportParams)
        case "0730":
            // 配置扫描常开&定时上报定时上报时间
            return dataParserGetDataSuccess(["success": success], .configScanAlwaysOnTimingReportTimePoint)
        case "0738":
            // 配置定时扫描&定时上报扫描时长
            return dataParserGetDataSuccess(["success": success], .configTimingScanTimingReportDuration)
        case "0739":
            // 配置定时扫描&定时上报定时扫描时间
            return dataParserGetDataSuccess(["success": success], .configTimingScanTimingReportScanTimePoint)
        case "073a":
            // 配置定时扫描&定时上报定时上报时间
            return dataParserGetDataSuccess(["success": success], .configTimingScanTimingReportReportTimePoint)
        case "0740":
            // 配置定期扫描&定时上报扫描参数
            return dataParserGetDataSuccess(["success": success], .configPeriodicScanTimingReportParams)
        case "0741":
            // 配置定期扫描&定时上报定时上报时间
            return dataParserGetDataSuccess(["success": success], .configPeriodicScanTimingReportReportTimePoint)
        case "0750":
            // 配置iBeacon上报内容
            return dataParserGetDataSuccess(["success": success], .configBeaconContent)
        case "0751":
            // 配置UID上报内容
            return dataParserGetDataSuccess(["success": success], .configUIDContent)
        case "0752":
            // 配置URL上报内容
            return dataParserGetDataSuccess(["success": success], .configURLContent)
        case "0753":
            // 配置TLM上报内容
            return dataParserGetDataSuccess(["success": success], .configTLMContent)
        case "0754":
            // 配置BXP-ACC上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPACCContent)
        case "0755":
            // 配置BXP-TH上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTHContent)
        case "0756":
            // 配置BXP-Device Info上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPDeviceInfoContent)
        case "0757":
            // 配置BXP-Tag上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTagContent)
        case "0759":
            // 配置BXP-Tof上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPTofContent)
        case "075a":
            // 配置BXP-Pir上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPPirContent)
        case "075b":
            // 配置BXP-iBeacon上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPBeaconContent)
        case "075c":
            // 配置BXP-Button上报内容
            return dataParserGetDataSuccess(["success": success], .configBXPButtonContent)
        case "075d":
            // 配置NanoBeacon
            return dataParserGetDataSuccess(["success": success], .configNanoBeaconContent)
        case "0770":
            // 配置Other Type Content
            return dataParserGetDataSuccess(["success": success], .configOtherTypeContent)
        case "0771":
            // 配置Other Block Data
            return dataParserGetDataSuccess(["success": success], .configOtherBlockOptions)
        case "0801":
            // 配置GPS极限上传开关
            return dataParserGetDataSuccess(["success": success], .configGPSExtremeMode)
        case "0830":
            // 配置GPS定位超时时间
            return dataParserGetDataSuccess(["success": success], .configGPSFixPositioningTimeout)
        case "0831":
            // 配置GPS定位PDOP
            return dataParserGetDataSuccess(["success": success], .configGPSFixPDOP)
        case "0900":
            // 读取多少天本地存储的数据
            return dataParserGetDataSuccess(["success": success], .readNumberOfDaysStoredData)
        case "0901":
            // 清除存储的所有数据
            return dataParserGetDataSuccess(["success": success], .clearAllDatas)
        case "0902":
            // 暂停/恢复数据传输
            return dataParserGetDataSuccess(["success": success], .pauseSendLocalData)
        default:
            return dataParserGetDataSuccess(["success": success], .default)
        }
    }

    // MARK: - 公共解析片段

    /// 电池信息（对应 OC `0101` / `0102` / `0103` 的解析字段）
    private static func batteryInformation(_ content: String) -> [String: Any] {
        [
            "workTimes": decimalString(content, 0, 8),
            "advCount": decimalString(content, 8, 8),
            "scanTime": decimalString(content, 16, 8),
            "gpsFixTime": decimalString(content, 24, 8),
            "axisWakeupTimes": decimalString(content, 32, 8),
            "powerIndicateTotalTime": decimalString(content, 40, 8),
            "bleIndicateTotalTime": decimalString(content, 48, 8),
            "loraIndicateTotalTime": decimalString(content, 56, 8),
            "gpsIndicateTotalTime": decimalString(content, 64, 8),
            "wifiIndicateTotalTime": decimalString(content, 72, 8),
            "loraSendCount": decimalString(content, 80, 8),
            "loraPowerConsumption": decimalString(content, 88, 8),
            "batteryPower": decimalString(content, 96, 8),
        ]
    }

    /// 各类信息包上行配置（类型 + 条数）
    private static func payloadData(_ content: String) -> [String: Any] {
        [
            "payloadType": decimalString(content, 0, 2),
            "number": decimalString(content, 2, 2),
        ]
    }

    /// Major / Minor 过滤范围
    private static func minMaxValues(_ content: String) -> [String: Any] {
        [
            "maxValue": decimalString(content, 4, 4),
            "minValue": decimalString(content, 0, 4),
        ]
    }

    // MARK: - Private method

    /// 取十六进制字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func hexSubstring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }

    /// 十六进制字符串转十进制数值（对应 OC `getDecimalWithHex:range:`）
    private static func decimalValue(_ content: String) -> Int {
        MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                range: NSRange(location: 0, length: content.count))
    }

    /// 整个十六进制字符串转十进制字符串（对应 OC `getDecimalStringWithHex:range:`）
    private static func decimalString(_ content: String) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: 0, length: content.count))
    }

    /// 指定范围的十六进制字符串转十进制字符串
    private static func decimalString(_ content: String, _ location: Int, _ length: Int) -> String {
        MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                     range: NSRange(location: location, length: length))
    }

    /// 取二进制字符串指定位置的 bit（对应 OC `[binary substringWithRange:NSMakeRange(index, 1)] isEqualToString:@"1"`）
    private static func binaryBit(_ binary: String, _ location: Int) -> Bool {
        hexSubstring(binary, location, 1) == "1"
    }

    /// Data 转 UTF8 字符串（对应 OC `initWithData:encoding:`）
    private static func utf8String(_ data: Data, offset: Int = 0) -> String {
        guard offset >= 0, offset <= data.count else {
            return ""
        }
        let subData = data.subdata(in: offset..<data.count)
        guard let string = String(data: subData, encoding: .utf8), !string.isEmpty else {
            return ""
        }
        return string
    }

    /// 组装最终返回结果（对应 OC `dataParserGetDataSuccess:operationID:`）
    private static func dataParserGetDataSuccess(_ returnData: [String: Any],
                                                 _ operationID: MKAISwiftTaskOperationID) -> [String: Any] {
        if returnData.isEmpty {
            return [:]
        }
        return [
            "returnData": returnData,
            "operationID": operationID.rawValue,
        ]
    }
}
