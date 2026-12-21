//
//  MKAISwiftPeriodicImmediatelyModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定期扫描&立即上报页数据模型（对应 OC `MKAIPeriodicImmediatelyModel`）
public class MKAISwiftPeriodicImmediatelyModel: NSObject, MKLoRaSwiftPeriodicImmediatelyPageProtocol {

    public var duration: String = ""

    public var interval: String = ""

    private let readQueue = DispatchQueue(label: "PeriodicScanImmediatelyReportQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPeriodicScanImmediatelyReport() {
                self.operationFailedBlock(with: "Read Data Error", block: failedBlock)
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

            if !self.configPeriodicScanImmediatelyReport() {
                self.operationFailedBlock(with: "Config Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPeriodicScanImmediatelyReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPeriodicScanImmediatelyReportParams(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKValid.safeString(result?["interval"])
            self.duration = MKValid.safeString(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPeriodicScanImmediatelyReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configPeriodicScanImmediatelyReportDuration(Int(duration) ?? 0,
                                                                          interval: Int(interval) ?? 0,
                                                                          sucBlock: {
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
        if !MKValid.isStringValid(duration) || (Int(duration) ?? 0) < 3 || (Int(duration) ?? 0) > 65535 {
            return false
        }
        if (Int(interval) ?? 0) < (Int(duration) ?? 0) {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "PeriodicScanImmediatelyReport",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
