//
//  MKAISwiftBatteryConsumptionModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule

/// 电池电量消耗页面数据模型（对应 OC `MKAIBatteryConsumptionModel`）
public class MKAISwiftBatteryConsumptionModel: NSObject {

    public var currentInfo: [String: Any] = [:]

    public var allInfo: [String: Any] = [:]

    public var lastInfo: [String: Any] = [:]

    private let readQueue = DispatchQueue(label: "BatteryConsumptionQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readCurrent() {
                self.operationFailedBlock(with: "Read Current Cycle Battery Information Error", block: failedBlock)
                return
            }
            if !self.readLast() {
                self.operationFailedBlock(with: "Read Last Cycle Battery Information Error", block: failedBlock)
                return
            }
            if !self.readAll() {
                self.operationFailedBlock(with: "Read All Cycle Battery Information Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    /// Read Current Cycle Battery Information
    private func readCurrent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBatteryInformation(sucBlock: { returnData in
            success = true
            self.currentInfo = self.fetchResult(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    /// Read Last Cycle Battery Information
    private func readLast() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLastCycleBatteryInformation(sucBlock: { returnData in
            success = true
            self.lastInfo = self.fetchResult(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    /// Read All Cycles Battery Information
    private func readAll() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readAllCycleBatteryInformation(sucBlock: { returnData in
            success = true
            self.allInfo = self.fetchResult(returnData)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func fetchResult(_ returnData: Any) -> [String: Any] {
        let result = (returnData as? [String: Any])?["result"] as? [String: Any]
        return result ?? [:]
    }

    private func operationFailedBlock(with msg: String, block: @escaping (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BatteryConsumption",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
