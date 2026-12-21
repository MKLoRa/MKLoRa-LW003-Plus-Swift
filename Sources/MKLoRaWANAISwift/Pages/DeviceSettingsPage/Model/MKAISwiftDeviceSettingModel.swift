//
//  MKAISwiftDeviceSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKAISwiftDeviceSettingModel: NSObject {

    public var timeZone: Int = 0

    public var lowPowerPayload: Bool = false

    public var lowPowerReportInterval: String = ""

    public var prompt: Int = 0

    private let readQueue = DispatchQueue(label: "DeviceSettingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readTimeZone() {
                self.operationFailedBlock(with: "Read Time Zone Error", block: failedBlock)
                return
            }
            if !self.readLowPowerPayload() {
                self.operationFailedBlock(with: "Read Low Power Payload Error", block: failedBlock)
                return
            }
            if !self.readLowPowerReportInterval() {
                self.operationFailedBlock(with: "Read Low Power Report Interval Error", block: failedBlock)
                return
            }
            if MKAISwiftConnectModel.shared.deviceType != "10" {
                if !self.readLowPowerPrompt() {
                    self.operationFailedBlock(with: "Read Low Power Prompt Error", block: failedBlock)
                    return
                }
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
            if !self.configTimeZone() {
                self.operationFailedBlock(with: "Config Timezone Error", block: failedBlock)
                return
            }
            if !self.configLowPowerPayload() {
                self.operationFailedBlock(with: "Config Low-Power Payload Switch Error", block: failedBlock)
                return
            }
            if !self.configLowPowerReportInterval() {
                self.operationFailedBlock(with: "Config Low-Power Report Interval Error", block: failedBlock)
                return
            }
            if MKAISwiftConnectModel.shared.deviceType != "10" {
                if !self.configLowPowerPrompt() {
                    self.operationFailedBlock(with: "Config Low-Power Prompt Error", block: failedBlock)
                    return
                }
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimeZone() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTimeZone(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeZone = (result?["timeZone"] as? Int ?? 0) + 24
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeZone() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTimeZone(timeZone - 24, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPayload() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerPayloadStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.lowPowerPayload = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPayload() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerPayloadStatus(lowPowerPayload, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerPrompt() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerPrompt(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.prompt = self.integerValue(result?["prompt"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerPrompt() -> Bool {
        var success = false
        let promptValue = MKAISwiftLowPowerPrompt(rawValue: prompt) ?? .tenPercent
        MKAISwiftInterface.ai_configLowPowerPrompt(promptValue, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerReportInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerPayloadInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.lowPowerReportInterval = MKValid.safeString(result?["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerReportInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerPayloadInterval(Int(lowPowerReportInterval) ?? 0, sucBlock: {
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
            let error = NSError(domain: "DeviceSettingParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if !MKValid.isStringValid(lowPowerReportInterval)
            || (Int(lowPowerReportInterval) ?? 0) < 1
            || (Int(lowPowerReportInterval) ?? 0) > 255 {
            return false
        }
        return true
    }

    private func integerValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }
}
