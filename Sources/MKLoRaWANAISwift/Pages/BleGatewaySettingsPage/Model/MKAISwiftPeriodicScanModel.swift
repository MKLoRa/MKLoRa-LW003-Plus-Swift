//
//  MKAISwiftPeriodicScanModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定期扫描&定期上报页数据模型（对应 OC `MKAIPeriodicScanModel`）
public class MKAISwiftPeriodicScanModel: NSObject, MKLoRaSwiftPeriodicScanPageProtocol {

    public var scanDuration: String = ""

    public var scanInterval: String = ""

    public var reportInterval: String = ""

    private let readQueue = DispatchQueue(label: "PeriodicScanPeriodicReportQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPeriodicScanPeriodicReport() {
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

            if !self.configPeriodicScanPeriodicReport() {
                self.operationFailedBlock(with: "Config Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPeriodicScanPeriodicReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPeriodicScanPeriodicReportParams(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.scanInterval = MKValid.safeString(result?["scanInterval"])
            self.scanDuration = MKValid.safeString(result?["scanDuration"])
            self.reportInterval = MKValid.safeString(result?["reportInterval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPeriodicScanPeriodicReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configPeriodicScanPeriodicReportDuration(Int(scanDuration) ?? 0,
                                                                      scanInterval: Int(scanInterval) ?? 0,
                                                                      reportInterval: Int(reportInterval) ?? 0,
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
        if !MKValid.isStringValid(scanInterval) || (Int(scanInterval) ?? 0) < 3 || (Int(scanInterval) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(scanDuration) || (Int(scanDuration) ?? 0) < 3 || (Int(scanDuration) ?? 0) > 65535 {
            return false
        }
        if !MKValid.isStringValid(reportInterval) || (Int(reportInterval) ?? 0) < 3 || (Int(reportInterval) ?? 0) > 65535 {
            return false
        }
        if (Int(scanInterval) ?? 0) < (Int(scanInterval) ?? 0) || (Int(reportInterval) ?? 0) < (Int(scanInterval) ?? 0) {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "PeriodicScanPeriodicReport",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
