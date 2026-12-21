//
//  MKAISwiftBXPTofContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-Tof 广播内容数据模型（对应 OC `MKAITofContentModel`）
public class MKAISwiftBXPTofContentModel: NSObject,
    MKAISwiftBXPTofContentProtocol,
    MKLoRaSwiftTofContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var mfg: Bool = false

    public var beacon: Bool = false

    public var battery: Bool = false

    public var ranging: Bool = false

    public var user: Bool = false

    public var subType: Bool = false

    public var deviceName: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    private let readQueue = DispatchQueue(label: "MKTofContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPTofContent() {
                self.operationFailedBlock(with: "Read MK-Tof Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPTofContent() {
                self.operationFailedBlock(with: "Config MK-Tof Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readBXPTofContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPTofContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.mfg = result?["mfg"] as? Bool ?? false
            self.beacon = result?["beacon"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.ranging = result?["ranging"] as? Bool ?? false
            self.user = result?["user"] as? Bool ?? false
            self.subType = result?["subType"] as? Bool ?? false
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

    private func configBXPTofContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBXPTofContent(self, sucBlock: {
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
            let error = NSError(domain: "MKTofContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
