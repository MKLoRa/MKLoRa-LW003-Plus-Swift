//
//  MKAISwiftFilterByBeaconModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// iBeacon / BXP-iBeacon Filter 页数据模型（对应 OC `MKAIFilterByBeaconModel`）
public class MKAISwiftFilterByBeaconModel: NSObject, MKLoRaSwiftFilterByBeaconPageProtocol {

    public var pageTitle: String = ""

    public var pageType: MKLoRaSwiftFilterByBeaconPageType = .beacon

    public var isOn: Bool = false

    public var uuid: String = ""

    public var minMajor: String = ""

    public var maxMajor: String = ""

    public var minMinor: String = ""

    public var maxMinor: String = ""

    private let readQueue = DispatchQueue(label: "filterBeaconQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            readBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            readBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        if pageType == .beacon {
            configBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        if pageType == .bxpBeacon {
            configBXPBeaconData(sucBlock: sucBlock, failedBlock: failedBlock)
            return
        }
        DispatchQueue.main.async {
            sucBlock()
        }
    }

    // MARK: - iBeacon

    private func readBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBeaconFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBeaconStatus(sucBlock: { returnData in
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

    private func configBeaconFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMajor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.minMajor = MKValid.safeString(result?["minValue"])
            self.maxMajor = MKValid.safeString(result?["maxValue"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMajor() -> Bool {
        var success = false
        var min = 0
        if MKValid.isStringValid(minMajor) {
            min = Int(minMajor) ?? 0
        }
        var max = 0
        if MKValid.isStringValid(maxMajor) {
            max = Int(maxMajor) ?? 0
        }
        MKAISwiftInterface.ai_configFilterByBeaconMajorWithMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterMinor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.minMinor = MKValid.safeString(result?["minValue"])
            self.maxMinor = MKValid.safeString(result?["maxValue"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterMinor() -> Bool {
        var success = false
        var min = 0
        if MKValid.isStringValid(minMinor) {
            min = Int(minMinor) ?? 0
        }
        var max = 0
        if MKValid.isStringValid(maxMinor) {
            max = Int(maxMinor) ?? 0
        }
        MKAISwiftInterface.ai_configFilterByBeaconMinorWithMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconFilterUUID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBeaconUUID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.uuid = MKValid.safeString(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconFilterUUID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - BXP-iBeacon

    private func readBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPBeaconFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterMajor() {
                self.operationFailedBlock(with: "Read Beacon Major Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterMinor() {
                self.operationFailedBlock(with: "Read Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.readBXPBeaconFilterUUID() {
                self.operationFailedBlock(with: "Read Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func configBXPBeaconData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterMajor() {
                self.operationFailedBlock(with: "Config Beacon Major Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterMinor() {
                self.operationFailedBlock(with: "Config Beacon Minor Error", block: failedBlock)
                return
            }

            if !self.configBXPBeaconFilterUUID() {
                self.operationFailedBlock(with: "Config Beacon UUID Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    private func readBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBXPBeaconStatus(sucBlock: { returnData in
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

    private func configBXPBeaconFilterStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByBXPBeaconStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMajor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBXPBeaconMajorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.minMajor = MKValid.safeString(result?["minValue"])
            self.maxMajor = MKValid.safeString(result?["maxValue"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMajor() -> Bool {
        var success = false
        var min = 0
        if MKValid.isStringValid(minMajor) {
            min = Int(minMajor) ?? 0
        }
        var max = 0
        if MKValid.isStringValid(maxMajor) {
            max = Int(maxMajor) ?? 0
        }
        MKAISwiftInterface.ai_configFilterByBXPBeaconMajorWithMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterMinor() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBXPBeaconMinorRange(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.minMinor = MKValid.safeString(result?["minValue"])
            self.maxMinor = MKValid.safeString(result?["maxValue"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterMinor() -> Bool {
        var success = false
        var min = 0
        if MKValid.isStringValid(minMinor) {
            min = Int(minMinor) ?? 0
        }
        var max = 0
        if MKValid.isStringValid(maxMinor) {
            max = Int(maxMinor) ?? 0
        }
        MKAISwiftInterface.ai_configFilterByBXPBeaconMinorWithMinValue(min, maxValue: max, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterByBXPBeaconUUID(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.uuid = MKValid.safeString(result?["uuid"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPBeaconFilterUUID() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByBXPBeaconUUID(uuid, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - Private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "filterBeaconParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if uuid.count > 32 || uuid.count % 2 != 0 {
            return false
        }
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
