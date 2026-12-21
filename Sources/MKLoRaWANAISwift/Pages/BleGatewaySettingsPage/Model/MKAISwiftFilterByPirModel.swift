//
//  MKAISwiftFilterByPirModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// MK-PIR Filter 页数据模型（对应 OC `MKAIFilterByPirModel`）
public class MKAISwiftFilterByPirModel: NSObject, MKLoRaSwiftFilterByPirPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// 0:Low delay     1:Medium delay      2:High delay   3:All
    public var delayStatus: Int = 0

    /// 0:Close  1:Open  2:All
    public var doorStatus: Int = 0

    /// 0:Low 1:Medium 2:High 3:All
    public var sensitivity: Int = 0

    /// 0: No motion detected  1:Motion detected   2:All
    public var detection: Int = 0

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterPirQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readDelayStatus() {
                self.operationFailedBlock(with: "Read Delay Status Error", block: failedBlock)
                return
            }

            if !self.readSensorSensitivity() {
                self.operationFailedBlock(with: "Read Sensor Sensitivity Error", block: failedBlock)
                return
            }

            if !self.readDetection() {
                self.operationFailedBlock(with: "Read Detection Status Error", block: failedBlock)
                return
            }

            if !self.readPirDoorStatus() {
                self.operationFailedBlock(with: "Read Pir Door Status Error", block: failedBlock)
                return
            }

            if !self.readFilterMajor() {
                self.operationFailedBlock(with: "Read Filter By Major Error", block: failedBlock)
                return
            }

            if !self.readFilterMinor() {
                self.operationFailedBlock(with: "Read Filter By Minor Error", block: failedBlock)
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

            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configDelayStatus() {
                self.operationFailedBlock(with: "Config Delay Status Error", block: failedBlock)
                return
            }

            if !self.configSensorSensitivity() {
                self.operationFailedBlock(with: "Config Sensor Sensitivity Error", block: failedBlock)
                return
            }

            if !self.configDetection() {
                self.operationFailedBlock(with: "Config Detection Status Error", block: failedBlock)
                return
            }

            if !self.configPirDoorStatus() {
                self.operationFailedBlock(with: "Config Pir Door Status Error", block: failedBlock)
                return
            }

            if !self.configFilterMajor() {
                self.operationFailedBlock(with: "Config Filter By Major Error", block: failedBlock)
                return
            }

            if !self.configFilterMinor() {
                self.operationFailedBlock(with: "Config Filter By Minor Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.isOn = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByPirStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDelayStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirDelayResponseStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.delayStatus = Int(MKValid.safeString(result?["status"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDelayStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByPirDelayResponseStatus(MKAISwiftDelayResponseStatus(rawValue: delayStatus) ?? .low,
                                                                   sucBlock: {
                                                                       success = true
                                                                       self.semaphore.signal()
                                                                   }, failedBlock: { _ in
                                                                       self.semaphore.signal()
                                                                   })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSensorSensitivity() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirSensorSensitivity(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.sensitivity = Int(MKValid.safeString(result?["sensitivity"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSensorSensitivity() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByPirSensorSensitivity(MKAISwiftSensorSensitivity(rawValue: sensitivity) ?? .low,
                                                                 sucBlock: {
                                                                     success = true
                                                                     self.semaphore.signal()
                                                                 }, failedBlock: { _ in
                                                                     self.semaphore.signal()
                                                                 })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDetection() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirDetectionStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.detection = Int(MKValid.safeString(result?["status"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDetection() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByPirDetectionStatus(MKAISwiftDetectionStatus(rawValue: detection) ?? .noMotionDetected,
                                                               sucBlock: {
                                                                   success = true
                                                                   self.semaphore.signal()
                                                               }, failedBlock: { _ in
                                                                   self.semaphore.signal()
                                                               })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPirDoorStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirDoorStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.doorStatus = Int(MKValid.safeString(result?["status"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPirDoorStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByPirDoorStatus(MKAISwiftDoorStatus(rawValue: doorStatus) ?? .close,
                                                          sucBlock: {
                                                              success = true
                                                              self.semaphore.signal()
                                                          }, failedBlock: { _ in
                                                              self.semaphore.signal()
                                                          })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterMajor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirMajorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let min = Int(MKValid.safeString(result?["minValue"])) ?? 0
            let max = Int(MKValid.safeString(result?["maxValue"])) ?? 0

            if min == 0 && max == 65535 {
                self.minMajor = ""
                self.maxMajor = ""
            } else {
                self.minMajor = MKValid.safeString(result?["minValue"])
                self.maxMajor = MKValid.safeString(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterMajor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            min = Int(minMajor) ?? 0
            max = Int(maxMajor) ?? 0
        } else {
            max = 65535
        }

        MKAISwiftInterface.ai_configFilterByPirMajorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFilterMinor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByPirMinorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let min = Int(MKValid.safeString(result?["minValue"])) ?? 0
            let max = Int(MKValid.safeString(result?["maxValue"])) ?? 0

            if min == 0 && max == 65535 {
                self.minMinor = ""
                self.maxMinor = ""
            } else {
                self.minMinor = MKValid.safeString(result?["minValue"])
                self.maxMinor = MKValid.safeString(result?["maxValue"])
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFilterMinor() -> Bool {
        var success = false
        var min = 0
        var max = 0
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            min = Int(minMinor) ?? 0
            max = Int(maxMinor) ?? 0
        } else {
            max = 65535
        }

        MKAISwiftInterface.ai_configFilterByPirMinorMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterPirParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if MKValid.isStringValid(minMinor) && !MKValid.isStringValid(maxMinor) {
            return false
        }
        if !MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            return false
        }
        if MKValid.isStringValid(minMinor) && MKValid.isStringValid(maxMinor) {
            if (Int(minMinor) ?? 0) < 0 || (Int(minMinor) ?? 0) > 65535 {
                return false
            }
            if (Int(maxMinor) ?? 0) < (Int(minMinor) ?? 0) || (Int(maxMinor) ?? 0) > 65535 {
                return false
            }
        }

        if MKValid.isStringValid(minMajor) && !MKValid.isStringValid(maxMajor) {
            return false
        }
        if !MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            return false
        }
        if MKValid.isStringValid(minMajor) && MKValid.isStringValid(maxMajor) {
            if (Int(minMajor) ?? 0) < 0 || (Int(minMajor) ?? 0) > 65535 {
                return false
            }
            if (Int(maxMajor) ?? 0) < (Int(minMajor) ?? 0) || (Int(maxMajor) ?? 0) > 65535 {
                return false
            }
        }

        return true
    }
}
