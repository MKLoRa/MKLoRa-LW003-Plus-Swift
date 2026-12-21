//
//  MKAISwiftMotionReportSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAISwiftMotionReportSettingModel: NSObject, MKLoRaSwiftMotionModePageProtocol {

    public var fixOnStart: Bool = false

    public var numberOfFixOnStart: String = ""

    /// Positioning Strategy（AF 隐藏策略行，保留协议要求字段）
    public var posStrategyOnStart: Int = 0

    public var fixInTrip: Bool = false

    public var reportIntervalInTrip: String = ""

    /// Positioning Strategy（AF 隐藏策略行，保留协议要求字段）
    public var posStrategyInTrip: Int = 0

    public var fixOnEnd: Bool = false

    public var tripEndTimeout: String = ""

    public var numberOfFixOnEnd: String = ""

    public var reportIntervalOnEnd: String = ""

    /// Positioning Strategy（AF 隐藏策略行，保留协议要求字段）
    public var posStrategyOnEnd: Int = 0

    public var fixOnStationary: Bool = false

    public var reportIntervalOnStationary: String = ""

    /// Positioning Strategy（AF 隐藏策略行，保留协议要求字段）
    public var posStrategyOnStationary: Int = 0

    public var notifyEventOnStart: Bool = false

    public var notifyEventInTrip: Bool = false

    public var notifyEventOnEnd: Bool = false

    private let readQueue = DispatchQueue(label: "motionModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftMotionModePageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readNotifyEventOnStart() {
                self.operationFailedBlock(with: "Read Notify Event On Start Error", block: failedBlock)
                return
            }
            if !self.readFixOnStart() {
                self.operationFailedBlock(with: "Read Fix On Start Error", block: failedBlock)
                return
            }
            if !self.readNotifyEventInTrip() {
                self.operationFailedBlock(with: "Read Notify Event In Trip Error", block: failedBlock)
                return
            }
            if !self.readFixInTrip() {
                self.operationFailedBlock(with: "Read Fix In Trip Error", block: failedBlock)
                return
            }
            if !self.readNotifyEventOnEnd() {
                self.operationFailedBlock(with: "Read Notify Event On End Error", block: failedBlock)
                return
            }
            if !self.readFixOnEnd() {
                self.operationFailedBlock(with: "Read Fix On End Error", block: failedBlock)
                return
            }
            if !self.readFixOnStationary() {
                self.operationFailedBlock(with: "Read Fix On Stationary Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Read Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalInTrip() {
                self.operationFailedBlock(with: "Read Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.readTripEndTimeout() {
                self.operationFailedBlock(with: "Read Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.readReportOnStationary() {
                self.operationFailedBlock(with: "Read Report Interval On Stationary Error", block: failedBlock)
                return
            }
            if !self.readNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Read Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.readReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Read Report Interval On End Error", block: failedBlock)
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
            if !self.configNotifyEventOnStart() {
                self.operationFailedBlock(with: "Config Notify Event On Start Error", block: failedBlock)
                return
            }
            if !self.configFixOnStart() {
                self.operationFailedBlock(with: "Config Fix On Start Error", block: failedBlock)
                return
            }
            if !self.configNotifyEventInTrip() {
                self.operationFailedBlock(with: "Config Notify Event In Trip Error", block: failedBlock)
                return
            }
            if !self.configFixInTrip() {
                self.operationFailedBlock(with: "Config Fix In Trip Error", block: failedBlock)
                return
            }
            if !self.configNotifyEventOnEnd() {
                self.operationFailedBlock(with: "Config Notify Event On End Error", block: failedBlock)
                return
            }
            if !self.configFixOnEnd() {
                self.operationFailedBlock(with: "Config Fix On End Error", block: failedBlock)
                return
            }
            if !self.configFixOnStationary() {
                self.operationFailedBlock(with: "Config Fix On Stationary Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnStart() {
                self.operationFailedBlock(with: "Config Number Of Fix On Start Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalInTrip() {
                self.operationFailedBlock(with: "Config Report Interval In Trip Error", block: failedBlock)
                return
            }
            if !self.configTripEndTimeout() {
                self.operationFailedBlock(with: "Config Trip End Timeout Error", block: failedBlock)
                return
            }
            if !self.configReportOnStationary() {
                self.operationFailedBlock(with: "Config Report Interval On Stationary Error", block: failedBlock)
                return
            }
            if !self.configNumberOfFixOnEnd() {
                self.operationFailedBlock(with: "Config Number Of Fix On End Error", block: failedBlock)
                return
            }
            if !self.configReportIntervalOnEnd() {
                self.operationFailedBlock(with: "Config Report Interval On End Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - 页面配置

    public var pageTitle: String {
        "Motion Report Settings"
    }

    public var hideStrategy: Bool {
        true
    }

    public func motionModePageSaveIcon() -> UIImage? {
        MKAISwiftResource.icon(name: "ai_slotSaveIcon")
    }

    public func motionModePageNavTitleFont() -> UIFont? {
        MKFont.font(15)
    }

    // MARK: - interface

    private func readNotifyEventOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsNotifyEventOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventOnStart = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsNotifyEventOnStart(notifyEventOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsFixOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnStart = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsFixOnStart(fixOnStart, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsNotifyEventInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventInTrip = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsNotifyEventInTrip(notifyEventInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsFixInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixInTrip = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsFixInTrip(fixInTrip, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNotifyEventOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsNotifyEventOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.notifyEventOnEnd = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNotifyEventOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsNotifyEventOnEnd(notifyEventOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsFixOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnEnd = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsFixOnEnd(fixOnEnd, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFixOnStationary() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeEventsFixOnStationaryState(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.fixOnStationary = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configFixOnStationary() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeEventsFixOnStationaryState(fixOnStationary, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeNumberOfFixOnStart(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnStart = result?["number"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnStart() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeNumberOfFixOnStart(Int(numberOfFixOnStart) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeReportIntervalInTrip(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalInTrip = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalInTrip() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeReportIntervalInTrip(Int64(reportIntervalInTrip) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTripEndTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeTripEndTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tripEndTimeout = result?["time"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTripEndTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeTripEndTimeout(Int(tripEndTimeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNumberOfFixOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeNumberOfFixOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.numberOfFixOnEnd = result?["number"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNumberOfFixOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeNumberOfFixOnEnd(Int(numberOfFixOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportIntervalOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMotionModeReportIntervalOnEnd(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalOnEnd = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportIntervalOnEnd() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configMotionModeReportIntervalOnEnd(Int(reportIntervalOnEnd) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportOnStationary() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readReportIntervalOnStationary(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.reportIntervalOnStationary = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportOnStationary() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configReportIntervalOnStationary(Int(reportIntervalOnStationary) ?? 0, sucBlock: {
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
            let error = NSError(domain: "motionModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(numberOfFixOnStart),
              let numberOfFixOnStartValue = Int(numberOfFixOnStart),
              numberOfFixOnStartValue >= 1,
              numberOfFixOnStartValue <= 10 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalInTrip),
              let reportIntervalInTripValue = Int(reportIntervalInTrip),
              reportIntervalInTripValue >= 10,
              reportIntervalInTripValue <= 86400 else {
            return false
        }
        guard MKValid.isStringValid(tripEndTimeout),
              let tripEndTimeoutValue = Int(tripEndTimeout),
              tripEndTimeoutValue >= 1,
              tripEndTimeoutValue <= 180 else {
            return false
        }
        guard MKValid.isStringValid(numberOfFixOnEnd),
              let numberOfFixOnEndValue = Int(numberOfFixOnEnd),
              numberOfFixOnEndValue >= 1,
              numberOfFixOnEndValue <= 10 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalOnStationary),
              let reportIntervalOnStationaryValue = Int(reportIntervalOnStationary),
              reportIntervalOnStationaryValue >= 1,
              reportIntervalOnStationaryValue <= 14400 else {
            return false
        }
        guard MKValid.isStringValid(reportIntervalOnEnd),
              let reportIntervalOnEndValue = Int(reportIntervalOnEnd),
              reportIntervalOnEndValue >= 10,
              reportIntervalOnEndValue <= 300 else {
            return false
        }
        return true
    }
}
