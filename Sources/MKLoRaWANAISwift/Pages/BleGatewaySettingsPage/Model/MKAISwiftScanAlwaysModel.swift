//
//  MKAISwiftScanAlwaysModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 扫描常开&定期上报页数据模型（对应 OC `MKAIScanAlwaysModel`）
public class MKAISwiftScanAlwaysModel: NSObject, MKLoRaSwiftScanAlwaysPageProtocol {

    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "ScanAlwaysOnQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readReportInterval() {
                self.operationFailedBlock(with: "Read Report Interval Error", block: failedBlock)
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

            if !self.configReportInterval() {
                self.operationFailedBlock(with: "Config Report Interval Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readReportInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readScanAlwaysOnPeriodicReportInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configScanAlwaysOnPeriodicReportInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func validParams() -> Bool {
        if !MKValid.isStringValid(interval) || (Int(interval) ?? 0) < 3 || (Int(interval) ?? 0) > 65535 {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "ScanAlwaysOnInterval",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
