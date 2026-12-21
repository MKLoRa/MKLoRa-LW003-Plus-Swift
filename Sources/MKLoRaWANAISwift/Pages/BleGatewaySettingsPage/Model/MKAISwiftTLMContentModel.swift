//
//  MKAISwiftTLMContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// EddyStone-TLM 广播内容数据模型（对应 OC `MKAITLMContentModel`）
public class MKAISwiftTLMContentModel: NSObject,
    MKAISwiftTLMContentProtocol,
    MKLoRaSwiftTLMContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var version: Bool = false

    public var battery: Bool = false

    public var temperature: Bool = false

    public var ADV_CNT: Bool = false

    public var SEC_CNT: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    /// 对应 OC `ADV_CNT`
    public var advCnt: Bool {
        get { ADV_CNT }
        set { ADV_CNT = newValue }
    }

    /// 对应 OC `SEC_CNT`
    public var secCnt: Bool {
        get { SEC_CNT }
        set { SEC_CNT = newValue }
    }

    private let readQueue = DispatchQueue(label: "TLMContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTLMContent() {
                self.operationFailedBlock(with: "Read TLM Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTLMContent() {
                self.operationFailedBlock(with: "Config TLM Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readTLMContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTLMContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.version = result?["version"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.ADV_CNT = result?["ADV_CNT"] as? Bool ?? false
            self.SEC_CNT = result?["SEC_CNT"] as? Bool ?? false
            self.advertising = result?["advertising"] as? Bool ?? false
            self.response = result?["response"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTLMContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTLMContent(self, sucBlock: {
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
            let error = NSError(domain: "TLMContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
