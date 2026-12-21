//
//  MKAISwiftOnOffSettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKAISwiftOnOffSettingsModel: NSObject {

    public var offByButton: Bool = false

    public var shutDownPayload: Bool = false

    public var autoPowerOn: Bool = false

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readOFFByButton() {
                self.operationFailedBlock(with: "Read OFF By Button Error", block: failedBlock)
                return
            }
            if !self.readShutDownPayload() {
                self.operationFailedBlock(with: "Read Shut-Down Payload Error", block: failedBlock)
                return
            }
            if !self.readAutoPowerOn() {
                self.operationFailedBlock(with: "Read Auto Power-on Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.configOffByButton() {
                self.operationFailedBlock(with: "Config OFF By Button Error", block: failedBlock)
                return
            }
            if !self.configShutDownPayload() {
                self.operationFailedBlock(with: "Config Shut-Down Payload Error", block: failedBlock)
                return
            }
            if !self.configAutoPowerOn() {
                self.operationFailedBlock(with: "Config Auto Power-on Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readOFFByButton() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTurnOffDeviceByButtonStatus(sucBlock: { returnData in
            success = true
            self.offByButton = self.boolValue(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configOffByButton() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTurnOffDeviceByButtonStatus(offByButton, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readShutDownPayload() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readShutDownPayloadStatus(sucBlock: { returnData in
            success = true
            self.shutDownPayload = self.boolValue(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configShutDownPayload() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configShutDownPayloadStatus(shutDownPayload, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAutoPowerOn() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readAutoPowerOnAfterCharging(sucBlock: { returnData in
            success = true
            self.autoPowerOn = self.boolValue(self.resultDic(returnData)["isOn"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAutoPowerOn() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configAutoPowerOnAfterCharging(autoPowerOn, sucBlock: {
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
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    private func boolValue(_ value: Any?) -> Bool {
        if let boolValue = value as? Bool {
            return boolValue
        }
        if let number = value as? NSNumber {
            return number.boolValue
        }
        return MKValid.safeString(value) == "1"
    }
}
