//
//  MKAISwiftFilterByTLMModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Eddystone-TLM Filter 页数据模型（对应 OC `MKAIFilterByTLMModel`）
public class MKAISwiftFilterByTLMModel: NSObject, MKLoRaSwiftFilterByTLMPageProtocol {

    public var pageTitle: String? = ""

    public var isOn: Bool = false

    /// 0:过滤所有TLM  1:过滤非加密类型TLM 2:过滤加密类型TLM
    public var tlm: Int = 0

    private let readQueue = DispatchQueue(label: "filterTLMQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readTLMVersion() {
                self.operationFailedBlock(with: "Read TLM Version Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// 配置过滤开关
    public func configFilterStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_configFilterByTLMStatus(isOn,
                                                      sucBlock: sucBlock,
                                                      failedBlock: { error in
                                                          failedBlock(error as NSError)
                                                      })
    }

    /// 配置TLM版本
    /// - Parameters:
    ///   - version: 0:Do not filter data.  1:Unencrypted TLM data. 2:Encrypted TLM data.
    public func configTLMVersion(_ version: Int,
                                 sucBlock: @escaping () -> Void,
                                 failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_configFilterByTLMVersion(MKAISwiftFilterByTLMVersion(rawValue: version) ?? .null,
                                                       sucBlock: sucBlock,
                                                       failedBlock: { error in
                                                           failedBlock(error as NSError)
                                                       })
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByTLMStatus(sucBlock: { returnData in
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

    private func readTLMVersion() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByTLMVersion(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tlm = Int(MKValid.safeString(result?["version"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterTLMParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
