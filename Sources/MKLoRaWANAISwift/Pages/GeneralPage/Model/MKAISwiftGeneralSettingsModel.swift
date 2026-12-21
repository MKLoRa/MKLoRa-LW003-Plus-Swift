//
//  MKAISwiftGeneralSettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKAISwiftGeneralSettingsModel: NSObject {

    /// Heartbeat Interval
    public var interval: String = ""

    /// Continuity Transfer Function
    public var transfer: Bool = false

    private let readQueue = DispatchQueue(label: "GeneralSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readHeartbeatInterval() {
                self.operationFailedBlock(with: "Read Heartbeat Interval Error", block: failedBlock)
                return
            }
            if !self.readContinuityTransferFunction() {
                self.operationFailedBlock(with: "Read Continuity Transfer Function Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configHeartbeatInterval() {
                self.operationFailedBlock(with: "Config Heartbeat Interval Error", block: failedBlock)
                return
            }
            if !self.configContinuityTransferFunction() {
                self.operationFailedBlock(with: "Config Continuity Transfer Function Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readHeartbeatInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readHeartbeatInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configHeartbeatInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configHeartbeatInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readContinuityTransferFunction() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readContinuityTransferFunctionStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.transfer = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configContinuityTransferFunction() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configContinuityTransferFunctionStatus(transfer, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "GeneralSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(interval),
              let intervalValue = Int(interval),
              intervalValue >= 1,
              intervalValue <= 14400 else {
            return false
        }
        return true
    }
}
