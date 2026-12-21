//
//  MKAISwiftFilterSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter Setting 页数据模型（对应 OC `MKAIFilterSettingModel`）
public class MKAISwiftFilterSettingModel: NSObject, MKLoRaSwiftFilterSettingPageProtocol {

    /// -127~0
    public var rssi: Int = 0

    /// 0:1M PHY (BLE 4.x)      1:1M PHY (BLE 5)    2:1M PHY (BLE 4.x + BLE 5)     3:Coded PHY(BLE 5)
    public var phy: Int = 0

    /// @[@"Null",@"Only MAC",@"Only ADV Name",@"Only Raw Data",@"ADV Name & Raw Data",@"MAC & ADV Name & Raw Data",@"ADV Name | Raw Data"]
    public var relationship: Int = 0

    private let readQueue = DispatchQueue(label: "BluetoothFilterSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterRssi() {
                self.operationFailedBlock(with: "Read Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.readPHYMode() {
                self.operationFailedBlock(with: "Read PHY Mode Error", block: failedBlock)
                return
            }

            if !self.readFilterRelationship() {
                self.operationFailedBlock(with: "Read Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterRssi() {
                self.operationFailedBlock(with: "Config Filter Rssi Error", block: failedBlock)
                return
            }

            if !self.configPHYMode() {
                self.operationFailedBlock(with: "Config PHY Mode Error", block: failedBlock)
                return
            }

            if !self.configFilterRelationship() {
                self.operationFailedBlock(with: "Config Filter Relationship Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterRssi() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readRssiFilterValue(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.rssi = Int(MKValid.safeString(result?["rssi"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRssi() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configRssiFilterValue(rssi, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPHYMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readScanningPHYType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.phy = Int(MKValid.safeString(result?["phyType"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPHYMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configScanningPHYType(MKAISwiftPHYMode(rawValue: phy) ?? .ble4, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterRelationship() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterRelationship(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.relationship = Int(MKValid.safeString(result?["relationship"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterRelationship() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterRelationship(MKAISwiftFilterRelationship(rawValue: relationship) ?? .null, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleFixParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if rssi < -127 || rssi > 0 {
            return false
        }
        return true
    }

    // MARK: - MKLoRaSwiftFilterSettingPageProtocol 子页面跳转

    public func filterSettingPagePushFilterByMac(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByMacController()
        let model = MKAISwiftFilterByMacModel()
        model.pageTitle = "Filter by MAC"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func filterSettingPagePushFilterByAdvName(from controller: UIViewController) {
        let vc = MKLoRaSwiftFilterByAdvNameController()
        let model = MKAISwiftFilterByAdvNameModel()
        model.pageTitle = "Filter by ADV Name"
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }

    public func filterSettingPagePushFilterByRawData(from controller: UIViewController) {
        let model = MKAISwiftFilterByRawDataModel()
        let vc = MKLoRaSwiftFilterByRawDataController()
        vc.pageProtocol = model
        controller.navigationController?.pushViewController(vc, animated: true)
    }
}
