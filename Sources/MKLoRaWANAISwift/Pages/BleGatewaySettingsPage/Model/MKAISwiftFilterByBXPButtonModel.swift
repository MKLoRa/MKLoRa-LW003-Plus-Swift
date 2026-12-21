//
//  MKAISwiftFilterByBXPButtonModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-Button Filter 页数据模型（对应 OC `MKAIFilterByBXPButtonModel`）
public class MKAISwiftFilterByBXPButtonModel: NSObject, MKLoRaSwiftFilterByBXPButtonPageProtocol {

    public var pageTitle: String = ""

    public var isOn: Bool = false

    /// Filter Single Press alarm message switch
    public var singlePress: Bool = false

    /// Filter Double Press alarm message switch
    public var doublePress: Bool = false

    /// Filter Long Press alarm message switch
    public var longPress: Bool = false

    /// Abnormal Inactivity
    public var abnormal: Bool = false

    private let readQueue = DispatchQueue(label: "filterButtonQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterStatus() {
                self.operationFailedBlock(with: "Read Filter Status Error", block: failedBlock)
                return
            }

            if !self.readButtonAlarmContent() {
                self.operationFailedBlock(with: "Read BXP-Button Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configFilterStatus() {
                self.operationFailedBlock(with: "Config Filter Status Error", block: failedBlock)
                return
            }

            if !self.configBXPButtonContent() {
                self.operationFailedBlock(with: "Config BXP-Button Content Error", block: failedBlock)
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
        MKAISwiftInterface.ai_readBXPButtonFilterStatus(sucBlock: { returnData in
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
        MKAISwiftInterface.ai_configFilterByBXPButtonStatus(isOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readButtonAlarmContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPButtonAlarmFilterStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.singlePress = result?["singlePresse"] as? Bool ?? false
            self.doublePress = result?["doublePresse"] as? Bool ?? false
            self.longPress = result?["longPresse"] as? Bool ?? false
            self.abnormal = result?["abnormal"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPButtonContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configFilterByBXPButtonAlarmStatus(singlePress,
                                                                 doublePress: doublePress,
                                                                 longPress: longPress,
                                                                 abnormalInactivity: abnormal,
                                                                 sucBlock: {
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
            let error = NSError(domain: "filterButtonParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
