//
//  MKAISwiftFilterByUIDModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-UID Filter 页数据模型（对应 OC `MKAIFilterByUIDModel`）
public class MKAISwiftFilterByUIDModel: NSObject, MKLoRaSwiftFilterByUIDPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    public var namespaceID: String? = ""

    public var instanceID: String? = ""

    private let readQueue = DispatchQueue(label: "filterUIDQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readNamespaceID() {
                self.operationFailedBlock(with: "Read Namespace ID Error", block: failedBlock)
                return
            }

            if !self.readInstanceID() {
                self.operationFailedBlock(with: "Read Instance ID Error", block: failedBlock)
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

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configNamespaceID() {
                self.operationFailedBlock(with: "Config Namespace ID Error", block: failedBlock)
                return
            }

            if !self.configInstanceID() {
                self.operationFailedBlock(with: "Config Instance ID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByUIDStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByUIDStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNamespaceID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByUIDNamespaceID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.namespaceID = MKValid.safeString(result?["namespaceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNamespaceID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByUIDNamespaceID(namespaceID ?? "", sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readInstanceID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByUIDInstanceID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.instanceID = MKValid.safeString(result?["instanceID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configInstanceID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByUIDInstanceID(instanceID ?? "", sucBlock: {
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
            let error = NSError(domain: "filterUIDParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        let namespaceID = self.namespaceID ?? ""
        let instanceID = self.instanceID ?? ""
        if namespaceID.count > 20 || instanceID.count > 12
            || namespaceID.count % 2 != 0 || instanceID.count % 2 != 0 {
            return false
        }
        return true
    }
}
