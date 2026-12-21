//
//  MKAISwiftScanReportModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 扫描&上报策略页数据模型（对应 OC `MKAIScanReportModel`）
public class MKAISwiftScanReportModel: NSObject, MKLoRaSwiftScanReportPageProtocol {

    /*
     0:No Scan & No report
     1:Timing scan & Immediately report
     2:Periodic scan & Immediately report
     3:Scan always on & Periodic report
     4:Periodic scan & Periodic report
     5:Scan always on & Timing report
     6:Timing scan & Timing report
     7:Periodic scan & Timing report
     */
    public var strategy: Int = 0

    private let readQueue = DispatchQueue(label: "ScanReportQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readStrategiesSelection() {
                self.operationFailedBlock(with: "Read Strategies Selection Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configStrategiesSelection() {
                self.operationFailedBlock(with: "Config Strategies Selection Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readStrategiesSelection() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readScanReportStrategies(sucBlock: { returnData in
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

    private func configStrategiesSelection() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configScanReportStrategy(MKAISwiftScanReportStrategy(rawValue: strategy) ?? .close,
                                                       sucBlock: {
                                                           success = true
                                                           self.semaphore.signal()
                                                       }, failedBlock: { _ in
                                                           self.semaphore.signal()
                                                       })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKLoRaSwiftScanReportPageProtocol

    public func scanReportPageChildProtocol(row: Int) -> Any? {
        if row == 0 {
            return MKAISwiftTimingImmediatelyModel()
        }
        if row == 1 {
            return MKAISwiftPeriodicImmediatelyModel()
        }
        if row == 2 {
            return MKAISwiftScanAlwaysModel()
        }
        if row == 3 {
            return MKAISwiftPeriodicScanModel()
        }
        if row == 4 {
            return MKAISwiftScanTimingModel()
        }
        if row == 5 {
            return MKAISwiftTimingReportModel()
        }
        if row == 6 {
            return MKAISwiftPeriodicTimingModel()
        }
        return nil
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "ScanReportParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
