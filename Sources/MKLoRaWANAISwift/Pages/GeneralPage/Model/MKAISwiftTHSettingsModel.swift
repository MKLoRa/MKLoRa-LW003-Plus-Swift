//
//  MKAISwiftTHSettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAISwiftTHSettingsModel: NSObject, MKLoRaSwiftTHSettingsPageProtocol {

    public var functionSwitch: Bool = false

    public var sampleRate: String = ""

    public var hasTemperature: Bool = false

    public var temperature: String? = nil

    public var hasHumidity: Bool = false

    public var humidity: String? = nil

    private let readQueue = DispatchQueue(label: "THSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftTHSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFunctionStatus() {
                self.operationFailedBlock(with: "Read Function Status Error", block: failedBlock)
                return
            }
            if !self.readSampleRate() {
                self.operationFailedBlock(with: "Read Sample Rate Error", block: failedBlock)
                return
            }
            if !self.readTemperature() {
                self.operationFailedBlock(with: "Read Temperature Error", block: failedBlock)
                return
            }
            if !self.readHumidity() {
                self.operationFailedBlock(with: "Read Humidity Error", block: failedBlock)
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
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configFunctionStatus() {
                self.operationFailedBlock(with: "Config Function Status Error", block: failedBlock)
                return
            }
            if !self.configSampleRate() {
                self.operationFailedBlock(with: "Config Sample Rate Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readFunctionStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTHFunctionStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.functionSwitch = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFunctionStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTHFunctionStatus(functionSwitch, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSampleRate() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTHSampleRate(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.sampleRate = result?["sampleRate"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configSampleRate() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTHSampleRate(Int(sampleRate) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTemperature() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTemperature(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.temperature = result?["temperature"] as? String ?? ""
            self.hasTemperature = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHumidity() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readHumidity(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.humidity = result?["humidity"] as? String ?? ""
            self.hasHumidity = result?["isOn"] as? Bool ?? false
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
            let error = NSError(domain: "THSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(sampleRate),
              let sampleRateValue = Int(sampleRate),
              sampleRateValue >= 1,
              sampleRateValue <= 10 else {
            return false
        }
        return true
    }
}
