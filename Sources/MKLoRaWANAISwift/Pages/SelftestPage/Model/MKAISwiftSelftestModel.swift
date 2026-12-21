//
//  MKAISwiftSelftestModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKSwiftBleModule

public class MKAISwiftSelftestModel: NSObject {

    public var thData: String = ""

    public var flash: String = ""

    public var axis: String = ""

    public var gps: String = ""

    public var pcbaStatus: String = ""

    //LoRa
    /// 0-2.2v  20-3.2v
    public var voltageThreshold1: Int = 0

    public var sampleInterval1: String = ""

    public var sampleTimes1: String = ""

    //GPS
    /// 0-2.2v  20-3.2v
    public var voltageThreshold2: Int = 0

    public var sampleInterval2: String = ""

    public var sampleTimes2: String = ""

    private let readQueue = DispatchQueue(label: "selftestQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readPCBAStatus() {
                self.operationFailedBlock(with: "Read PCBA Status Error", block: failedBlock)
                return
            }
            if !self.readSelftestStatus() {
                self.operationFailedBlock(with: "Read Self Test Status Error", block: failedBlock)
                return
            }
            if !self.readLowPowerLoRaVoltageThreshold() {
                self.operationFailedBlock(with: "Read LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.readLowPowerLoRaMinSampleInterval() {
                self.operationFailedBlock(with: "Read LoRa Sample Interval Error", block: failedBlock)
                return
            }
            if !self.readLowPowerLoRaSampleTimes() {
                self.operationFailedBlock(with: "Read LoRa Sample Times Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSVoltageThreshold() {
                self.operationFailedBlock(with: "Read GPS Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSMinSampleInterval() {
                self.operationFailedBlock(with: "Read GPS Sample Interval Error", block: failedBlock)
                return
            }
            if !self.readLowPowerGPSSampleTimes() {
                self.operationFailedBlock(with: "Read GPS Sample Times Error", block: failedBlock)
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

            if !self.configLowPowerLoRaVoltageThreshold() {
                self.operationFailedBlock(with: "Config LoRa Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.configLowPowerLoRaMinSampleInterval() {
                self.operationFailedBlock(with: "Config LoRa Sample Interval Error", block: failedBlock)
                return
            }
            if !self.configLowPowerLoRaSampleTimes() {
                self.operationFailedBlock(with: "Config LoRa Sample Times Error", block: failedBlock)
                return
            }

            if !self.configLowPowerGPSVoltageThreshold() {
                self.operationFailedBlock(with: "Config GPS Voltage Threshold Error", block: failedBlock)
                return
            }
            if !self.configLowPowerGPSMinSampleInterval() {
                self.operationFailedBlock(with: "Config GPS Sample Interval Error", block: failedBlock)
                return
            }
            if !self.configLowPowerGPSSampleTimes() {
                self.operationFailedBlock(with: "Config GPS Sample Times Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPCBAStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPCBAStatus(sucBlock: { returnData in
            success = true
            self.pcbaStatus = MKValid.safeString(self.resultDic(returnData)["status"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSelftestStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readSelftestStatus(sucBlock: { returnData in
            success = true
            let binary = MKSwiftBleSDKAdopter.binaryByhex(MKValid.safeString(self.resultDic(returnData)["status"]))
            self.flash = self.bit(binary, at: 7)
            self.thData = self.bit(binary, at: 6)
            self.axis = self.bit(binary, at: 5)
            self.gps = self.bit(binary, at: 4)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerLoRaVoltageThreshold(sucBlock: { returnData in
            success = true
            self.voltageThreshold1 = self.integerValue(self.resultDic(returnData)["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaVoltageThreshold() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerLoRaVoltageThreshold(voltageThreshold1 + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerLoRaMinSampleInterval(sucBlock: { returnData in
            success = true
            self.sampleInterval1 = MKValid.safeString(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaMinSampleInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerLoRaMinSampleInterval(Int(sampleInterval1) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerLoRaSampleTimes(sucBlock: { returnData in
            success = true
            self.sampleTimes1 = MKValid.safeString(self.resultDic(returnData)["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerLoRaSampleTimes() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerLoRaSampleTimes(Int(sampleTimes1) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSVoltageThreshold() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerGPSVoltageThreshold(sucBlock: { returnData in
            success = true
            self.voltageThreshold2 = self.integerValue(self.resultDic(returnData)["threshold"]) - 44
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSVoltageThreshold() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerGPSVoltageThreshold(voltageThreshold2 + 44, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSMinSampleInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerGPSMinSampleInterval(sucBlock: { returnData in
            success = true
            self.sampleInterval2 = MKValid.safeString(self.resultDic(returnData)["interval"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSMinSampleInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerGPSMinSampleInterval(Int(sampleInterval2) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerGPSSampleTimes() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerGPSSampleTimes(sucBlock: { returnData in
            success = true
            self.sampleTimes2 = MKValid.safeString(self.resultDic(returnData)["times"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerGPSSampleTimes() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLowPowerGPSSampleTimes(Int(sampleTimes2) ?? 0, sucBlock: {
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
        if voltageThreshold1 < 0 || voltageThreshold1 > 20 {
            return false
        }
        if !MKValid.isStringValid(sampleInterval1) || (Int(sampleInterval1) ?? 0) < 1 || (Int(sampleInterval1) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(sampleTimes1) || (Int(sampleTimes1) ?? 0) < 1 || (Int(sampleTimes1) ?? 0) > 100 {
            return false
        }

        if voltageThreshold2 < 0 || voltageThreshold2 > 20 {
            return false
        }
        if !MKValid.isStringValid(sampleInterval2) || (Int(sampleInterval2) ?? 0) < 1 || (Int(sampleInterval2) ?? 0) > 1440 {
            return false
        }
        if !MKValid.isStringValid(sampleTimes2) || (Int(sampleTimes2) ?? 0) < 1 || (Int(sampleTimes2) ?? 0) > 100 {
            return false
        }

        return true
    }

    private func bit(_ binary: String, at location: Int) -> String {
        guard location >= 0, location < binary.count else {
            return ""
        }
        let index = binary.index(binary.startIndex, offsetBy: location)
        return String(binary[index])
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func integerValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }

    private func operationFailedBlock(with msg: String, block: @escaping (Error) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "selftest",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
