//
//  MKAISwiftFilterByTofModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftBleModule
import MKLoRaSwiftCommonModule

/// MK-TOF Filter 页数据模型（对应 OC `MKAIFilterByTofModel`）
public class MKAISwiftFilterByTofModel: NSObject, MKLoRaSwiftFilterByTofPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// MFG code 列表，最多 10 个
    public var codeList: [String] = []

    private let readQueue = DispatchQueue(label: "FilterByTagQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readCodeList() {
                self.operationFailedBlock(with: "Read Code List Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(codeList: [String],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams(codeList) {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configCodeList(codeList) {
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
        MKAISwiftInterface.ai_readFilterBXPTofStatus(sucBlock: { returnData in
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
        MKAISwiftInterface.ai_configFilterByTofStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCodeList() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterBXPTofMfgCodeList(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.codeList = result?["codeList"] as? [String] ?? []
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCodeList(_ list: [String]) -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterBXPTofList(list, sucBlock: {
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
            let error = NSError(domain: "FilterByTofParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams(_ codeList: [String]) -> Bool {
        if codeList.count > 10 {
            return false
        }
        for codeID in codeList {
            if codeID.count % 2 != 0 || !MKValid.isStringValid(codeID) || codeID.count > 4
                || !MKSwiftBleSDKAdopter.checkHexCharacter(codeID) {
                return false
            }
        }
        return true
    }
}
