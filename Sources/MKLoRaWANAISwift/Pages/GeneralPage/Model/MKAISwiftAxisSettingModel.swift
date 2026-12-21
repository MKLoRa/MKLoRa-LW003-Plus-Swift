//
//  MKAISwiftAxisSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAISwiftAxisSettingModel: NSObject, MKLoRaSwiftAxisSettingPageProtocol {

    public var wakeupThreshold: String = ""

    public var wakeupDuration: String = ""

    public var motionThreshold: String = ""

    public var motionDuration: String = ""

    private let readQueue = DispatchQueue(label: "axisSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftAxisSettingPageProtocol

    public func read(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readWakeupConditions() {
                self.operationFailedBlock(with: "Read Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.readMotionConditions() {
                self.operationFailedBlock(with: "Read Motion Conditions Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func config(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configWakeupConditions() {
                self.operationFailedBlock(with: "Config Wakeup Conditions Error", block: failedBlock)
                return
            }
            if !self.configMotionConditions() {
                self.operationFailedBlock(with: "Config Motion Conditions Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readWakeupConditions() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readThreeAxisWakeupConditions(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.wakeupThreshold = result?["threshold"] as? String ?? ""
            self.wakeupDuration = result?["duration"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configWakeupConditions() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configThreeAxisWakeupConditions(Int(wakeupThreshold) ?? 0,
                                                              duration: Int(wakeupDuration) ?? 0,
                                                              sucBlock: {
                                                                  success = true
                                                                  self.semaphore.signal()
                                                              }, failedBlock: { _ in
                                                                  self.semaphore.signal()
                                                              })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMotionConditions() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readThreeAxisMotionParameters(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.motionThreshold = result?["threshold"] as? String ?? ""
            self.motionDuration = result?["duration"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configMotionConditions() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configThreeAxisMotionParameters(Int(motionThreshold) ?? 0,
                                                              duration: Int(motionDuration) ?? 0,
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

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "axisSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        guard MKValid.isStringValid(wakeupThreshold),
              let wakeupThresholdValue = Int(wakeupThreshold),
              wakeupThresholdValue >= 1,
              wakeupThresholdValue <= 20 else {
            return false
        }
        guard MKValid.isStringValid(wakeupDuration),
              let wakeupDurationValue = Int(wakeupDuration),
              wakeupDurationValue >= 1,
              wakeupDurationValue <= 10 else {
            return false
        }
        guard MKValid.isStringValid(motionThreshold),
              let motionThresholdValue = Int(motionThreshold),
              motionThresholdValue >= 10,
              motionThresholdValue <= 250 else {
            return false
        }
        guard MKValid.isStringValid(motionDuration),
              let motionDurationValue = Int(motionDuration),
              motionDurationValue >= 1,
              motionDurationValue <= 50 else {
            return false
        }
        return true
    }
}
