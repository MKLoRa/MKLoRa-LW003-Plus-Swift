//
//  MKAISwiftIndicatorSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKAISwiftIndicatorSettingModel: NSObject, MKAISwiftIndicatorSettingsProtocol {

    /// V1.0.3 or later
    public var supportGps: Bool = true

    public var lowPower: Bool = false

    public var charging: Bool = false

    public var fullCharged: Bool = false

    public var broadcast: Bool = false

    public var inFix: Bool = false

    public var fixSuccess: Bool = false

    public var fixFailed: Bool = false

    private let readQueue = DispatchQueue(label: "IndicatorSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public override init() {
        super.init()
        supportGps = true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readIndicatorSettings() {
                self.operationFailedBlock(with: "Read Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.configIndicatorSettings() {
                self.operationFailedBlock(with: "Config Indicator Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readIndicatorSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readIndicatorSettings(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
            self.lowPower = result["lowPower"] as? Bool ?? false
            self.charging = result["charging"] as? Bool ?? false
            self.fullCharged = result["fullCharged"] as? Bool ?? false
            self.broadcast = result["broadcast"] as? Bool ?? false
            self.inFix = result["inFix"] as? Bool ?? false
            self.fixSuccess = result["fixSuccess"] as? Bool ?? false
            self.fixFailed = result["fixFailed"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configIndicatorSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configIndicatorSettings(self, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "IndicatorSettings",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
