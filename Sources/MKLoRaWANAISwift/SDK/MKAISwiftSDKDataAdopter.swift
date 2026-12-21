//
//  MKAISwiftSDKDataAdopter.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKSwiftBleModule

/// 数据转换工具（对应 OC `MKAISDKDataAdopter`）
public enum MKAISwiftSDKDataAdopter {

    // MARK: - 枚举转换

    /// 低电提示对应的指令值
    public static func fetchLowPowerPromptString(_ prompt: MKAISwiftLowPowerPrompt) -> String {
        switch prompt {
        case .tenPercent:
            return "00"
        case .twentyPercent:
            return "01"
        case .thirtyPercent:
            return "02"
        case .fortyPercent:
            return "03"
        case .fiftyPercent:
            return "04"
        }
    }

    /// LoRaWAN 频段对应的指令值
    public static func lorawanRegionString(_ region: MKAISwiftLoRaWANRegion) -> String {
        switch region {
        case .as923:
            return "00"
        case .au915:
            return "01"
        case .eu868:
            return "05"
        case .kr920:
            return "06"
        case .in865:
            return "07"
        case .us915:
            return "08"
        case .ru864:
            return "09"
        case .as923_1:
            return "0a"
        case .as923_2:
            return "0b"
        case .as923_3:
            return "0c"
        case .as923_4:
            return "0d"
        }
    }

    /// 蓝牙发射功率对应的指令值
    public static func fetchTxPower(_ txPower: MKAISwiftTxPower) -> String {
        switch txPower {
        case .eight8dBm:
            return "08"
        case .seven7dBm:
            return "07"
        case .six6dBm:
            return "06"
        case .five5dBm:
            return "05"
        case .four4dBm:
            return "04"
        case .three3dBm:
            return "03"
        case .two2dBm:
            return "02"
        case .zero0dBm:
            return "00"
        case .neg4dBm:
            return "fc"
        case .neg8dBm:
            return "f8"
        case .neg12dBm:
            return "f4"
        case .neg16dBm:
            return "f0"
        case .neg20dBm:
            return "ec"
        case .neg40dBm:
            return "d8"
        }
    }

    /// 实际值转换为0dBm、4dBm等
    /// - Parameter content: 指令中的实际值
    public static func fetchTxPowerValueString(_ content: String) -> String {
        if content == "08" {
            return "8dBm"
        }
        if content == "07" {
            return "7dBm"
        }
        if content == "06" {
            return "6dBm"
        }
        if content == "05" {
            return "5dBm"
        }
        if content == "04" {
            return "4dBm"
        }
        if content == "03" {
            return "3dBm"
        }
        if content == "02" {
            return "2dBm"
        }
        if content == "00" {
            return "0dBm"
        }
        if content == "fc" {
            return "-4dBm"
        }
        if content == "f8" {
            return "-8dBm"
        }
        if content == "f4" {
            return "-12dBm"
        }
        if content == "f0" {
            return "-16dBm"
        }
        if content == "ec" {
            return "-20dBm"
        }
        if content == "d8" {
            return "-40dBm"
        }
        return "0dBm"
    }

    /// LoRaWAN 消息类型对应的指令值
    public static func fetchMessageTypeString(_ messageType: MKAISwiftMessageType) -> String {
        switch messageType {
        case .unconfirmed:
            return "00"
        case .confirmed:
            return "01"
        }
    }

    /// 数据保留策略对应的指令值
    public static func fetchDataRetentionStrategyString(_ strategy: MKAISwiftDataRetentionStrategy) -> String {
        switch strategy {
        case .currentCyclePriority:
            return "00"
        case .nextCyclePriority:
            return "01"
        }
    }

    /// 上报数据最大长度对应的指令值
    public static func fetchReportDataMaxLengthString(_ level: MKAISwiftReportDataMaxLengthType) -> String {
        switch level {
        case .level1:
            return "00"
        case .level2:
            return "01"
        }
    }

    /// 扫描上报策略对应的指令值
    public static func fetchScanReportStrategyString(_ strategy: MKAISwiftScanReportStrategy) -> String {
        switch strategy {
        case .close:
            return "00"
        case .timingScanImmediatelyReport:
            return "01"
        case .periodicScanImmediatelyReport:
            return "02"
        case .scanAlwaysOnPeriodicReport:
            return "03"
        case .periodicScanPeriodicReport:
            return "04"
        case .scanAlwaysOnTimingReport:
            return "05"
        case .timingScanTimingReport:
            return "06"
        case .periodicScanTimingReport:
            return "07"
        }
    }

    /// 重复数据过滤规则对应的指令值
    public static func fetchDuplicateDataFilter(_ filter: MKAISwiftDuplicateDataFilter) -> String {
        switch filter {
        case .none:
            return "00"
        case .mac:
            return "01"
        case .macAndDataType:
            return "02"
        case .macAndRawData:
            return "03"
        }
    }

    /// 蓝牙扫描 PHY 对应的指令值
    public static func fetchPHYTypeString(_ mode: MKAISwiftPHYMode) -> String {
        switch mode {
        case .ble4:
            return "00"
        case .ble5:
            return "01"
        case .ble4AndBle5:
            return "02"
        case .codedBle5:
            return "03"
        }
    }

    /// Other 过滤逻辑关系对应的指令值
    public static func parseOtherRelationshipToCmd(_ relationship: MKAISwiftFilterByOther) -> String {
        switch relationship {
        case .a:
            return "00"
        case .ab:
            return "01"
        case .aOrB:
            return "02"
        case .abc:
            return "03"
        case .abOrC:
            return "04"
        case .aOrBOrC:
            return "05"
        }
    }

    // MARK: - 时间点

    /// 组装定时扫描时间点
    public static func fetchScanTimePoint(_ dataList: [MKAISwiftScanTimePointProtocol]) -> String {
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
            resultString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 1)
        }
        return resultString
    }

    /// 解析定时扫描时间点
    public static func parseScanTimePoint(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 2 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 2
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 2, 2)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 144 {
                // 如果是144，表示00:00
                hour = tempValue / 6
                minuteGear = tempValue % 6
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }

        return tempList
    }

    /// 组装定时模式上报时间点
    public static func fetchTimingModeReportingTimePoint(_ dataList: [MKAISwiftTimingModeReportingTimePointProtocol]) -> String {
        if dataList.count > 10 {
            return ""
        }
        if dataList.isEmpty {
            return "00"
        }
        var resultString = MKSwiftBleSDKAdopter.fetchHexValue(UInt(2 * dataList.count), byteLen: 1)
        for data in dataList {
            if data.hour < 0 || data.hour > 23 || data.minuteGear < 0 || data.minuteGear > 59 {
                return ""
            }
            let timeValue: Int
            if data.hour == 0 && data.minuteGear == 0 {
                timeValue = 1440
            } else {
                timeValue = 60 * data.hour + data.minuteGear
            }
            resultString += MKSwiftBleSDKAdopter.fetchHexValue(UInt(timeValue), byteLen: 2)
        }
        return resultString
    }

    /// 解析定时模式上报时间点
    public static func parseTimingModeReportingTimePoint(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        if content == "00" {
            return []
        }
        let totalByte = content.count / 4
        var tempList: [[String: Any]] = []

        for i in 0..<totalByte {
            let tempString = substring(content, i * 4, 4)
            let tempValue = MKSwiftBleSDKAdopter.getDecimalWithHex(tempString,
                                                                  range: NSRange(location: 0, length: tempString.count))
            var hour = 0
            var minuteGear = 0
            if tempValue < 1440 {
                hour = tempValue / 60
                minuteGear = tempValue % 60
            }
            tempList.append([
                "hour": hour,
                "minuteGear": minuteGear,
            ])
        }

        return tempList
    }

    // MARK: - 过滤规则解析

    /// 过滤的 MAC / TagID / MFG code 列表
    public static func parseFilterMacList(_ content: String) -> [String] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [String] = []
        var i = 0
        while i < content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)
            index += subLen * 2
            dataList.append(subContent)
            i += 1
        }
        return dataList
    }

    /// 过滤的 Adv Name 列表
    public static func parseFilterAdvNameList(_ contentList: [Data]) -> [String] {
        if contentList.isEmpty {
            return []
        }
        var contentData = Data()
        for tempData in contentList {
            contentData.append(tempData)
        }
        if contentData.isEmpty {
            return []
        }
        var index = 0
        var advNameList: [String] = []
        var i = 0
        while i < contentData.count {
            if index >= contentData.count {
                break
            }
            let lenData = contentData.subdata(in: index..<(index + 1))
            let lenString = MKSwiftBleSDKAdopter.hexStringFromData(lenData)
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(lenString,
                                                               range: NSRange(location: 0, length: lenString.count))
            if index + 1 + subLen > contentData.count {
                break
            }
            let subData = contentData.subdata(in: (index + 1)..<(index + 1 + subLen))
            if let advName = String(data: subData, encoding: .utf8) {
                advNameList.append(advName)
            }
            index += (subLen + 1)
            i += 1
        }
        return advNameList
    }

    /// 将协议中的数值对应到原型中去
    public static func parseOtherRelationship(_ other: String) -> String {
        if other.isEmpty {
            return "0"
        }
        if other == "00" {
            // A
            return "0"
        }
        if other == "01" {
            // A&B
            return "1"
        }
        if other == "02" {
            // A|B
            return "2"
        }
        if other == "03" {
            // A & B & C
            return "3"
        }
        if other == "04" {
            // (A & B) | C
            return "4"
        }
        if other == "05" {
            // A | B | C
            return "5"
        }
        return "0"
    }

    /// 解析 Other 当前过滤条件列表
    public static func parseOtherFilterConditionList(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 4 {
            return []
        }
        var index = 0
        var dataList: [[String: Any]] = []
        var i = 0
        while i < content.count {
            if index >= content.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                               range: NSRange(location: index, length: 2))
            index += 2
            if content.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(content, index, subLen * 2)

            let type = substring(subContent, 0, 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                    range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                  range: NSRange(location: 4, length: 2))
            let dataString = substring(subContent, 6, max(subContent.count - 6, 0))

            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
                "data": dataString,
            ]

            index += subLen * 2
            dataList.append(dataDic)
            i += 1
        }
        return dataList
    }

    /// 校验 raw 过滤数据是否合法
    public static func isConfirmRawFilterProtocol(_ rawProtocol: MKAISwiftBLEFilterRawDataProtocol) -> Bool {
        if rawProtocol.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            rawProtocol.dataType = "00"
        }
        if rawProtocol.dataType == "00" {
            rawProtocol.minIndex = 0
            rawProtocol.maxIndex = 0
        }
        if rawProtocol.dataType.isEmpty
            || rawProtocol.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.dataType) {
            return false
        }
        if rawProtocol.minIndex == 0 && rawProtocol.maxIndex == 0 {
            if rawProtocol.rawData.isEmpty
                || rawProtocol.rawData.count > 58
                || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.rawData)
                || (rawProtocol.rawData.count % 2 != 0) {
                return false
            }
            return true
        }
        if rawProtocol.minIndex < 0 || rawProtocol.minIndex > 29
            || rawProtocol.maxIndex < 0 || rawProtocol.maxIndex > 29 {
            return false
        }
        if rawProtocol.minIndex == 0 && rawProtocol.maxIndex != 0 {
            return false
        }
        if rawProtocol.maxIndex < rawProtocol.minIndex {
            return false
        }
        if rawProtocol.rawData.isEmpty
            || rawProtocol.rawData.count > 58
            || !MKSwiftBleSDKAdopter.checkHexCharacter(rawProtocol.rawData) {
            return false
        }
        let totalLen = (rawProtocol.maxIndex - rawProtocol.minIndex + 1) * 2
        if rawProtocol.rawData.count != totalLen {
            return false
        }
        return true
    }

    /// 校验 Other 数据块过滤条件是否合法
    public static func isConfirmOtherBlockProtocol(_ otherProtocol: MKAISwiftOtherTypeBlockDataProtocol) -> Bool {
        if otherProtocol.dataType.isEmpty {
            // 新需求，DataType 为空等同于 00
            otherProtocol.dataType = "00"
        }
        if otherProtocol.dataType.isEmpty
            || otherProtocol.dataType.count != 2
            || !MKSwiftBleSDKAdopter.checkHexCharacter(otherProtocol.dataType) {
            return false
        }

        if otherProtocol.minIndex < 1 || otherProtocol.minIndex > 29
            || otherProtocol.maxIndex < 1 || otherProtocol.maxIndex > 29 {
            return false
        }
        if otherProtocol.maxIndex < otherProtocol.minIndex {
            return false
        }

        return true
    }

    /// 解析 Other 数据块过滤条件列表
    public static func parseOtherBlockOptionList(_ content: String) -> [[String: Any]] {
        if content.isEmpty || content.count < 6 {
            return []
        }
        var totalNumber = content.count / 6
        if content.count % 6 != 0 {
            totalNumber += 1
        }
        var dataList: [[String: Any]] = []
        for i in 0..<totalNumber {

            let subContent = substring(content, i * 6, 6)

            let type = substring(subContent, 0, 2)
            let start = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                    range: NSRange(location: 2, length: 2))
            let end = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent,
                                                                  range: NSRange(location: 4, length: 2))

            let dataDic: [String: Any] = [
                "type": type,
                "start": start,
                "end": end,
            ]

            dataList.append(dataDic)
        }
        return dataList
    }

    // MARK: - 上报内容组装

    /// iBeacon 上报内容
    public static func fetchBeaconContentString(_ content: MKAISwiftBeaconContentProtocol) -> String {
        let lowString = bitString(content.advertising)
            + bitString(content.measured)
            + bitString(content.minor)
            + bitString(content.major)
            + bitString(content.uuid)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "0000000" + bitString(content.response)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// UID 上报内容
    public static func fetchUIDContentString(_ content: MKAISwiftUIDContentProtocol) -> String {
        let binary = bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.instanceID)
            + bitString(content.namespaceID)
            + bitString(content.measured)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// URL 上报内容
    public static func fetchURLContentString(_ content: MKAISwiftURLContentProtocol) -> String {
        let binary = "0"
            + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.url)
            + bitString(content.measured)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(binary)
    }

    /// TLM 上报内容
    public static func fetchTLMContentString(_ content: MKAISwiftTLMContentProtocol) -> String {
        let lowString = bitString(content.secCnt)
            + bitString(content.advCnt)
            + bitString(content.temperature)
            + bitString(content.battery)
            + bitString(content.version)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "000000" + bitString(content.response) + bitString(content.advertising)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-iBeacon 上报内容
    public static func fetchBXPBeaconContentString(_ content: MKAISwiftBxpBeaconContentProtocol) -> String {
        let lowString = bitString(content.txPower)
            + bitString(content.measured)
            + bitString(content.minor)
            + bitString(content.major)
            + bitString(content.uuid)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "00000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.advInterval)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-DeviceInfo 上报内容
    public static func fetchBXPDeviceInfoContentString(_ content: MKAISwiftBxpDeviceInfoContentProtocol) -> String {
        let lowString = bitString(content.deviceProperty)
            + bitString(content.battery)
            + bitString(content.advInterval)
            + bitString(content.rangingData)
            + bitString(content.txPower)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.deviceName)
            + bitString(content.firmwareVersion)
            + bitString(content.switchStatus)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-ACC 上报内容
    public static func fetchBXPACCContentString(_ content: MKAISwiftBxpACCContentProtocol) -> String {
        let lowString = bitString(content.sampleRate)
            + bitString(content.battery)
            + bitString(content.advInterval)
            + bitString(content.rangingData)
            + bitString(content.txPower)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.axisData)
            + bitString(content.motionThreshold)
            + bitString(content.fullScale)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-T&H 上报内容
    public static func fetchBXPTHContentString(_ content: MKAISwiftBxpTHContentProtocol) -> String {
        let lowString = bitString(content.temperature)
            + bitString(content.battery)
            + bitString(content.advInterval)
            + bitString(content.rangingData)
            + bitString(content.txPower)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "00000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.humidity)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-Button 上报内容
    public static func fetchBXPButtonContentString(_ content: MKAISwiftBxpButtonContentProtocol) -> String {
        let lowString = bitString(content.firmwareType)
            + bitString(content.deviceID)
            + bitString(content.triggerCount)
            + bitString(content.statusFlag)
            + bitString(content.frameType)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let centerString = bitString(content.txPower)
            + bitString(content.battery)
            + bitString(content.rangingData)
            + bitString(content.temperature)
            + bitString(content.axisData)
            + bitString(content.motionThreshold)
            + bitString(content.fullScale)
            + bitString(content.deviceName)
        let highString = "000000" + bitString(content.response) + bitString(content.advertising)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexCenter = MKSwiftBleSDKAdopter.getHexByBinary(centerString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexCenter + hexLow
    }

    /// NanoBeacon 上报内容
    public static func fetchNanoBeaconContentString(_ content: MKAISwiftNanoBeaconProtocol) -> String {
        let lowString = bitString(content.secCnt)
            + bitString(content.temperature)
            + bitString(content.voltage)
            + bitString(content.advType)
            + bitString(content.mfgID)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "000000" + bitString(content.advertising) + bitString(content.triggerStatus)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-Tag 上报内容
    public static func fetchBXPTagContentString(_ content: MKAISwiftBxpTagContentProtocol) -> String {
        let lowString = bitString(content.temperature)
            + bitString(content.axisData)
            + bitString(content.motionCount)
            + bitString(content.hallCount)
            + bitString(content.sensorStatus)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "00" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.deviceName)
            + bitString(content.tagID)
            + bitString(content.battery)
            + bitString(content.humidity)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-Tof 上报内容
    public static func fetchBXPTofContentString(_ content: MKAISwiftBxpTofContentProtocol) -> String {
        let lowString = bitString(content.user)
            + bitString(content.ranging)
            + bitString(content.battery)
            + bitString(content.beacon)
            + bitString(content.mfg)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "0000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.deviceName)
            + bitString(content.subType)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// BXP-Pir 上报内容
    public static func fetchBXPPirContentString(_ content: MKAISwiftBxpPirContentProtocol) -> String {
        let lowString = bitString(content.battery)
            + bitString(content.sensorDetection)
            + bitString(content.sensorSensitivity)
            + bitString(content.doorStatus)
            + bitString(content.pirDelayResponse)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        let highString = "00" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.deviceName)
            + bitString(content.rssi1m)
            + bitString(content.minor)
            + bitString(content.major)
        let hexLow = MKSwiftBleSDKAdopter.getHexByBinary(lowString)
        let hexHigh = MKSwiftBleSDKAdopter.getHexByBinary(highString)
        return hexHigh + hexLow
    }

    /// Other Type Content 上报内容
    public static func fetchOtherTypeContentString(_ content: MKAISwiftBaseContentProtocol) -> String {
        let string = "000" + bitString(content.response)
            + bitString(content.advertising)
            + bitString(content.timestamp)
            + bitString(content.rssi)
            + bitString(content.macAddress)
        return MKSwiftBleSDKAdopter.getHexByBinary(string)
    }

    // MARK: - Private method

    /// 布尔值转二进制位（对应 OC `(xxx ? @"1" : @"0")`）
    private static func bitString(_ value: Bool) -> String {
        value ? "1" : "0"
    }

    /// 取字符串指定位置的子串（对应 OC `substringWithRange:`），越界返回空字符串
    private static func substring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }
}
