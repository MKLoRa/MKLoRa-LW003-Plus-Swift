//
//  MKAISwiftSynDataModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

public class MKAISwiftSynDataModel: NSObject, MKLoRaSwiftSynDataPageProtocol, MKAISwiftStorageDataDelegate {

    private var receiveHandler: ((String) -> Void)?

    private lazy var formatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "YYYY/MM/dd hh:mm:ss"
        return formatter
    }()

    // MARK: - MKLoRaSwiftSynDataPageProtocol 设备通信

    public func readNumberOfDaysStoredData(days: Int,
                                           sucBlock: @escaping () -> Void,
                                           failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_readNumberOfDaysStoredData(days, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func pauseSendLocalData(_ pause: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_pauseSendLocalData(pause, sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func clearAllDatas(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_clearAllDatas(sucBlock: sucBlock, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func startReceiveStorageData(handler: @escaping (String) -> Void) {
        receiveHandler = handler
        _ = MKAISwiftCentralManager.shared.notifyStorageData(true)
        MKAISwiftCentralManager.shared.dataDelegate = self
    }

    public func stopReceiveStorageData() {
        _ = MKAISwiftCentralManager.shared.notifyStorageData(false)
    }

    public func keepAlive() {
        MKAISwiftInterface.ai_readIndicatorSettings(sucBlock: { _ in
        }, failedBlock: { _ in
        })
    }

    // MARK: - 数据解析

    public func parseSynDataSummary(_ content: String) -> [String: Any] {
        let number = MKSwiftBleSDKAdopter.getDecimalWithHex(content, range: NSRange(location: 10, length: 2))
        let totalSum = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content, range: NSRange(location: 12, length: 4))
        return [
            "dataNumber": number,
            "totalSum": MKValid.safeString(totalSum),
        ]
    }

    public func parseSynDataContent(_ content: String) -> [[String: Any]] {
        guard content.count > 12 else { return [] }
        let contentString = String(content[content.index(content.startIndex, offsetBy: 12)...])

        var index = 0
        var dataList: [[String: Any]] = []
        for _ in 0 ..< contentString.count {
            if index >= contentString.count {
                break
            }
            let subLen = MKSwiftBleSDKAdopter.getDecimalWithHex(contentString, range: NSRange(location: index, length: 2))
            index += 2
            if contentString.count < (index + subLen * 2) {
                break
            }
            let subContent = substring(contentString, index, subLen * 2)
            let deviceType = MKSwiftBleSDKAdopter.getDecimalStringWithHex(subContent, range: NSRange(location: 0, length: 2))

            let time = MKSwiftBleSDKAdopter.getDecimalWithHex(subContent, range: NSRange(location: 2, length: 8))
            let timezone = MKSwiftBleSDKAdopter.signedHexTurnToInt(substring(subContent, 10, 2))
            formatter.timeZone = TimeZone(secondsFromGMT: Int(Double(timezone) * 0.5 * 60 * 60))
            let date = Date(timeIntervalSince1970: TimeInterval(time))
            let timestamp = formatter.string(from: date)
            var tempMac = substring(subContent, 12, 12)
            tempMac = tempMac.uppercased()
            let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                    substring(tempMac, 0, 2),
                                    substring(tempMac, 2, 2),
                                    substring(tempMac, 4, 2),
                                    substring(tempMac, 6, 2),
                                    substring(tempMac, 8, 2),
                                    substring(tempMac, 10, 2))

            let rssi = MKSwiftBleSDKAdopter.signedHexTurnToInt(substring(subContent, 24, 2))
            let rawData = "0x" + substring(subContent, 26, subContent.count - 26)

            index += subLen * 2
            let dic: [String: Any] = [
                "timestamp": timestamp,
                "timezone": "\(timezone)",
                "deviceType": deviceType,
                "macAddress": macAddress,
                "rssi": "\(rssi)",
                "rawData": rawData,
            ]
            dataList.append(dic)
        }
        return dataList
    }

    // MARK: - 本地缓存

    public func readLocalData(sucBlock: @escaping ([[String: Any]]) -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftSyncDatabaseManager.readDataList(databaseName: "LoRaWANBVDB",
                                                    tableName: "LoRaWANBVTable",
                                                    sucBlock: sucBlock,
                                                    failedBlock: failedBlock)
    }

    @discardableResult
    public func clearLocalData() -> Bool {
        MKLoRaSwiftSyncDatabaseManager.clearDataTable(databaseName: "LoRaWANBVDB",
                                                      tableName: "LoRaWANBVTable")
    }

    public func saveLocalDataList(_ dataList: [[String: Any]],
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftSyncDatabaseManager.insertDataList(dataList,
                                                      databaseName: "LoRaWANBVDB",
                                                      tableName: "LoRaWANBVTable",
                                                      sucBlock: sucBlock,
                                                      failedBlock: failedBlock)
    }

    // MARK: - 页面配置

    public var synDataPageTitle: String {
        "Local Data Sync"
    }

    public var synDataPageExportFileName: String {
        "LoRaWAN-BV Data.txt"
    }

    public var synDataPageDaysKey: String {
        "ai_readRecordDataDayNumKey"
    }

    public var synDataPageTotalSumKey: String {
        "ai_recordDataTotalSumKey"
    }

    public var synDataPageShowMacAddress: Bool {
        true
    }

    public var synDataPageShowRSSI: Bool {
        true
    }

    public var synDataPageShowDeviceType: Bool {
        true
    }

    public var synDataPageExportDetail: Bool {
        false
    }

    public var synDataPagePauseOnBack: Bool {
        true
    }

    public func synDataPageIcon(type: MKLoRaSwiftSynDataPageIconType) -> UIImage? {
        switch type {
        case .syncEnable:
            return MKAISwiftResource.icon(name: "ai_sync_enableIcon")
        case .syncDisable:
            return MKAISwiftResource.icon(name: "ai_sync_disableIcon")
        case .deleteEnable:
            return MKAISwiftResource.icon(name: "ai_delete_enableIcon")
        case .deleteDisable:
            return MKAISwiftResource.icon(name: "ai_delete_disableIcon")
        case .exportEnable:
            return MKAISwiftResource.icon(name: "ai_export_enableIcon")
        case .exportDisable:
            return MKAISwiftResource.icon(name: "ai_export_disableIcon")
        }
    }

    // MARK: - MKAISwiftStorageDataDelegate

    public func mk_ai_receiveStorageData(_ content: String) {
        receiveHandler?(content)
    }

    // MARK: - private method

    /// 取字符串指定位置的子串（越界返回空字符串）
    private func substring(_ content: String, _ location: Int, _ length: Int) -> String {
        guard location >= 0, length >= 0, location + length <= content.count else {
            return ""
        }
        let start = content.index(content.startIndex, offsetBy: location)
        let end = content.index(start, offsetBy: length)
        return String(content[start..<end])
    }
}
