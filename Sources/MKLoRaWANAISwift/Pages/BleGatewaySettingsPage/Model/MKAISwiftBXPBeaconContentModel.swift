//
//  MKAISwiftBXPBeaconContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-iBeacon 广播内容数据模型（对应 OC `MKAIBXPBeaconContentModel`）
public class MKAISwiftBXPBeaconContentModel: NSObject,
    MKAISwiftBXPBeaconContentProtocol,
    MKLoRaSwiftBXPBeaconContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var uuid: Bool = false

    public var major: Bool = false

    public var minor: Bool = false

    /// Measured RSSI@1M
    public var measured: Bool = false

    public var txPower: Bool = false

    public var advInterval: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    private let readQueue = DispatchQueue(label: "BXPBeaconContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPBeaconContent() {
                self.operationFailedBlock(with: "Read BXPBeacon Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPBeaconContent() {
                self.operationFailedBlock(with: "Config BXPBeacon Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readBXPBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.uuid = result?["uuid"] as? Bool ?? false
            self.major = result?["major"] as? Bool ?? false
            self.minor = result?["minor"] as? Bool ?? false
            self.measured = result?["measured"] as? Bool ?? false
            self.txPower = result?["txPower"] as? Bool ?? false
            self.advInterval = result?["advInterval"] as? Bool ?? false
            self.advertising = result?["advertising"] as? Bool ?? false
            self.response = result?["response"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBXPBeaconContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPBeaconContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
