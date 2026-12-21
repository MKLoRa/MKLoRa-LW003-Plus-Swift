//
//  MKAISwiftBXPInfoContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-DeviceInfo 广播内容数据模型（对应 OC `MKAIBXPInfoContentModel`）
public class MKAISwiftBXPInfoContentModel: NSObject,
    MKAISwiftBXPDeviceInfoContentProtocol,
    MKLoRaSwiftBXPInfoContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var txPower: Bool = false

    public var rangingData: Bool = false

    public var advInterval: Bool = false

    public var battery: Bool = false

    public var deviceProperty: Bool = false

    public var switchStatus: Bool = false

    public var firmwareVersion: Bool = false

    public var deviceName: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    private let readQueue = DispatchQueue(label: "BXPDeviceInfoContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPDeviceInfoContent() {
                self.operationFailedBlock(with: "Read BXPDeviceInfo Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPDeviceInfoContent() {
                self.operationFailedBlock(with: "Config BXPDeviceInfo Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readBXPDeviceInfoContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPDeviceInfoContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.txPower = result?["txPower"] as? Bool ?? false
            self.rangingData = result?["rangingData"] as? Bool ?? false
            self.advInterval = result?["advInterval"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.deviceProperty = result?["deviceProperty"] as? Bool ?? false
            self.switchStatus = result?["switchStatus"] as? Bool ?? false
            self.firmwareVersion = result?["firmwareVersion"] as? Bool ?? false
            self.deviceName = result?["deviceName"] as? Bool ?? false
            self.advertising = result?["advertising"] as? Bool ?? false
            self.response = result?["response"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPDeviceInfoContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBXPDeviceInfoContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPDeviceInfoContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
