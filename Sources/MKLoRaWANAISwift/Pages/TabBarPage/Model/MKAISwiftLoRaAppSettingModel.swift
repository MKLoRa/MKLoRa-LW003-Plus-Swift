//
//  MKAISwiftLoRaAppSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Application Settings 页面数据模型（对应 OC `MKAILoRaAppSettingModel`）
public class MKAISwiftLoRaAppSettingModel: MKLoRaSwiftApplicationPageProtocol {

    public var timeSyncInterval = ""

    public var checkInterval = ""

    private let readQueue = DispatchQueue(label: "LoRaAppSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {}

    // MARK: - MKLoRaSwiftApplicationPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Read Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.readNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Read Network Check Interval Error", block: failedBlock)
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
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configTimeSyncInterval() {
                self.operationFailedBlockWithMsg("Config Time Sync Interval Error", block: failedBlock)
                return
            }
            if !self.configNetworkCheckInterval() {
                self.operationFailedBlockWithMsg("Config Network Check Interval Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public var checkIntervalTitle: String {
        "Network Check Interval"
    }

    public var showMulticaseGroup: Bool {
        true
    }

    public func pushToMulticaseGroupPage(from controller: UIViewController) {
        MainActor.assumeIsolated {
            let vc = MKLoRaSwiftMulticaseGroupController()
            vc.pageProtocol = MKAISwiftMulticaseGroupModel()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
    }

    public func pushToMessageTypePage(from controller: UIViewController) {
        MainActor.assumeIsolated {
            let vc = MKAISwiftMessageTypeController()
            controller.navigationController?.pushViewController(vc, animated: true)
        }
    }

    // MARK: - interface

    private func readTimeSyncInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanTimeSyncInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeSyncInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeSyncInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTimeSyncInterval(Int(timeSyncInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNetworkCheckInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanNetworkCheckInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.checkInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNetworkCheckInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLorawanNetworkCheckInterval(Int(checkInterval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "LoRaAppSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(timeSyncInterval) || (Int(timeSyncInterval) ?? 0) < 0 || (Int(timeSyncInterval) ?? 0) > 255 {
            return false
        }
        if !MKValid.isStringValid(checkInterval) || (Int(checkInterval) ?? 0) < 0 || (Int(checkInterval) ?? 0) > 255 {
            return false
        }
        return true
    }
}
