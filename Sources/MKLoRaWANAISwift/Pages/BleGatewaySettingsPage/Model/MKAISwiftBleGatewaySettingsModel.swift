//
//  MKAISwiftBleGatewaySettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

/// 蓝牙网关设置页数据模型（对应 OC `MKAIBleGatewaySettingsModel`）
public class MKAISwiftBleGatewaySettingsModel: NSObject {

    /// Advertising Packet Report Only
    public var advReport: Bool = false

    /// Duplicate Data Filter 0:No  1:MAC   2:MAC+Data Type 3:MAC+Raw Data
    public var filter: Int = 0

    /// Report Data Max Length 0:Level 1 1:Level 2
    public var dataLen: Int = 0

    /// Data Retention Strategy. 0:Current Cycle Priority  1:Next Cycle Priority
    public var strategy: Int = 0

    private let readQueue = DispatchQueue(label: "GatewayQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readDuplicateDataFilter() {
                self.operationFailedBlock(with: "Read Duplicate Data Filter Error", block: failedBlock)
                return
            }

            if !self.readReportDataMaxLength() {
                self.operationFailedBlock(with: "Read Report Data Max Length Error", block: failedBlock)
                return
            }

            if !self.readDataRetentionStrategy() {
                self.operationFailedBlock(with: "Read Data Retention Strategy Error", block: failedBlock)
                return
            }

            if !self.readAdvPacket() {
                self.operationFailedBlock(with: "Read Advertising Packet Report Only Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configDuplicateDataFilter() {
                self.operationFailedBlock(with: "Config Duplicate Data Filter Error", block: failedBlock)
                return
            }

            if !self.configReportDataMaxLength() {
                self.operationFailedBlock(with: "Config Report Data Max Length Error", block: failedBlock)
                return
            }

            if !self.configDataRetentionStrategy() {
                self.operationFailedBlock(with: "Config Data Retention Strategy Error", block: failedBlock)
                return
            }

            if !self.configAdvPacket() {
                self.operationFailedBlock(with: "Config Advertising Packet Report Only Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readDuplicateDataFilter() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readDuplicateDataFilter(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.filter = Int(MKValid.safeString(result?["filter"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDuplicateDataFilter() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDuplicateDataFilter(MKAISwiftDuplicateDataFilter(rawValue: filter) ?? MKAISwiftDuplicateDataFilter.none,
                                                        sucBlock: {
                                                            success = true
                                                            self.semaphore.signal()
                                                        }, failedBlock: { _ in
                                                            self.semaphore.signal()
                                                        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportDataMaxLength() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readReportDataMaxLength(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.dataLen = Int(MKValid.safeString(result?["level"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportDataMaxLength() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configReportDataMaxLength(MKAISwiftReportDataMaxLengthType(rawValue: dataLen) ?? .level1,
                                                        sucBlock: {
                                                            success = true
                                                            self.semaphore.signal()
                                                        }, failedBlock: { _ in
                                                            self.semaphore.signal()
                                                        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDataRetentionStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readDataRetentionStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = Int(MKValid.safeString(result?["strategy"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDataRetentionStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDataRetentionStrategy(MKAISwiftDataRetentionStrategy(rawValue: strategy) ?? .currentCyclePriority,
                                                          sucBlock: {
                                                              success = true
                                                              self.semaphore.signal()
                                                          }, failedBlock: { _ in
                                                              self.semaphore.signal()
                                                          })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvPacket() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPUploadBroadcast(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advReport = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvPacket() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBXPUploadBroadcastStatus(advReport, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "GatewaySettings",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
