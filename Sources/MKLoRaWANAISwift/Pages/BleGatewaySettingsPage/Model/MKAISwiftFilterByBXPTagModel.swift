//
//  MKAISwiftFilterByBXPTagModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// BXP-T&S Filter 页数据模型（对应 OC `MKAIFilterByBXPTagModel`）
public class MKAISwiftFilterByBXPTagModel: NSObject, MKLoRaSwiftFilterByBXPTagPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// Precise Match Tag ID
    public var precise: Bool = false

    /// Reverse Filter Tag ID
    public var reverse: Bool = false

    /// TagID 列表，最多 10 个
    public var tagIDList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByTagQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readFilterPreciseMatch() {
                self.operationFailedBlock(with: "Read Filter Precise Match Error", block: failedBlock)
                return
            }

            if !self.readReverseFilter() {
                self.operationFailedBlock(with: "Read Reverse Filter Error", block: failedBlock)
                return
            }

            if !self.readTagIDList() {
                self.operationFailedBlock(with: "Read TagID List Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(tagIDList: [String],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(tagIDList) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configFilterPreciseMatch() {
                self.operationFailedBlock(with: "Config Filter Precise Match Error", block: failedBlock)
                return
            }

            if !self.configReverseFilter() {
                self.operationFailedBlock(with: "Config Reverse Filter Error", block: failedBlock)
                return
            }

            if !self.configTagIDList(tagIDList) {
                self.operationFailedBlock(with: "Config TagID List Error", block: failedBlock)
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
        MKAISwiftInterface.ai_readFilterByBXPTagIDStatus(sucBlock: { returnData in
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
        MKAISwiftInterface.ai_configFilterByBXPTagIDStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterPreciseMatch() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPreciseMatchTagIDStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.precise = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterPreciseMatch() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configPreciseMatchTagIDStatus(precise, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReverseFilter() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readReverseFilterTagIDStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reverse = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReverseFilter() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configReverseFilterTagIDStatus(reverse, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTagIDList() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterBXPTagIDList(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tagIDList = result?["tagIDList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTagIDList(_ list: [String]) -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterBXPTagIDList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByTagParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ tagIDList: [String]) -> Bool {
        if tagIDList.count > 10 {
            return false
        }
        for tagID in tagIDList {
            if tagID.count % 2 != 0 || !MKValid.isStringValid(tagID) || tagID.count > 12
                || !MKSwiftBleSDKAdopter.checkHexCharacter(tagID) {
                return false
            }
        }
        return true
    }
}
