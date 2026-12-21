//
//  MKAISwiftMulticaseGroupModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Multicase Group 页面数据模型（对应 OC `MKAIMulticaseGroupModel`）
public class MKAISwiftMulticaseGroupModel: MKLoRaSwiftMulticaseGroupPageProtocol {

    public var isOn = false

    public var mcAddr = ""

    public var mcAppSkey = ""

    public var mcNwkSkey = ""

    private let readQueue = DispatchQueue(label: "MulticaseGroupQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftMulticaseGroupPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readGroupStatus() {
                self.operationFailedBlockWithMsg("Read Multicase Group Status Error", block: failedBlock)
                return
            }
            if !self.readMcAddr() {
                self.operationFailedBlockWithMsg("Read McAddr Error", block: failedBlock)
                return
            }
            if !self.readMcAppSkey() {
                self.operationFailedBlockWithMsg("Read McAppSkey Error", block: failedBlock)
                return
            }
            if !self.readMcNwkSkey() {
                self.operationFailedBlockWithMsg("Read McNwkSkey Error", block: failedBlock)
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
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configMcAddr() {
                self.operationFailedBlockWithMsg("Config McAddr Error", block: failedBlock)
                return
            }
            if !self.configMcAppSkey() {
                self.operationFailedBlockWithMsg("Config McAppSkey Error", block: failedBlock)
                return
            }
            if !self.configMcNwkSkey() {
                self.operationFailedBlockWithMsg("Config McNwkSkey Error", block: failedBlock)
                return
            }
            if !self.configGroupStatus() {
                self.operationFailedBlockWithMsg("Config Multicase Group Status Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readGroupStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMulticaseGroupStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = (result?["isOn"] as? Bool) ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGroupStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMulticaseGroupStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMcAddr() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMcAddr(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mcAddr = MKValid.safeString(result?["mcAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMcAddr() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMcADDR(mcAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMcAppSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMcAppSkey(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mcAppSkey = MKValid.safeString(result?["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMcAppSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMcAPPSKEY(mcAppSkey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMcNwkSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMcNwkSkey(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.mcNwkSkey = MKValid.safeString(result?["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMcNwkSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMcNWKSKEY(mcNwkSkey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "MulticaseGroupParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if isOn {
            if !MKValid.isStringValid(mcAddr) || mcAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(mcNwkSkey) || mcNwkSkey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(mcAppSkey) || mcAppSkey.count != 32 {
                return false
            }
        }
        return true
    }
}
