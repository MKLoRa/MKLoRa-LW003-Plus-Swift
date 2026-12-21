//
//  MKAISwiftTimingReportModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定时扫描&定时上报页数据模型（对应 OC `MKAITimingReportModel`）
public class MKAISwiftTimingReportModel: NSObject, MKLoRaSwiftTimingReportPageProtocol {

    public var duration: String = ""

    public var scanPointList: [MKLoRaSwiftScanTimePointModel] = []

    public var reportPointList: [MKLoRaSwiftScanTimePointModel] = []

    private let readQueue = DispatchQueue(label: "timingModeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftTimingReportPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readScanDuration() {
                self.operationFailedBlock(with: "Read Scan Duration Error", block: failedBlock)
                return
            }

            if !self.readScanTimePoint() {
                self.operationFailedBlock(with: "Read Scan Time Point Error", block: failedBlock)
                return
            }

            if !self.readReportTimePoint() {
                self.operationFailedBlock(with: "Read Report Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configScanPointList(scanList: [MKLoRaSwiftScanTimePointModel],
                                    reportPointList: [MKLoRaSwiftScanTimePointModel],
                                    sucBlock: @escaping () -> Void,
                                    failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }

            if !self.configScanDuration() {
                self.operationFailedBlock(with: "Config Scan Duration Error", block: failedBlock)
                return
            }

            if !self.configScanTimePoint(scanList) {
                self.operationFailedBlock(with: "Config Scan Time Point Error", block: failedBlock)
                return
            }

            if !self.configReportTimePoint(reportPointList) {
                self.operationFailedBlock(with: "Config Report Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readScanDuration() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTimingScanTimingReportDuration(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.duration = MKValid.safeString(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configScanDuration() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTimingScanTimingReportDuration(Int(duration) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readScanTimePoint() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTimingScanTimingReportScanTimePoint(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftScanTimePointModel] = []
            for params in pointList {
                let pointModel = MKLoRaSwiftScanTimePointModel()
                pointModel.hour = params["hour"] as? Int ?? 0
                pointModel.minuteGear = params["minuteGear"] as? Int ?? 0
                tempList.append(pointModel)
            }
            self.scanPointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configScanTimePoint(_ pointList: [MKLoRaSwiftScanTimePointModel]) -> Bool {
        var success = false
        let dataList: [MKAISwiftScanTimePointProtocol] = pointList.map {
            MKAISwiftTimePoint(hour: $0.hour, minuteGear: $0.minuteGear)
        }
        MKAISwiftInterface.ai_configTimingScanTimingReportScanTimePoint(dataList, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readReportTimePoint() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTimingScanTimingReportReportTimePoint(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftScanTimePointModel] = []
            for params in pointList {
                let pointModel = MKLoRaSwiftScanTimePointModel()
                pointModel.hour = params["hour"] as? Int ?? 0
                pointModel.minuteGear = params["minuteGear"] as? Int ?? 0
                tempList.append(pointModel)
            }
            self.reportPointList = tempList
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configReportTimePoint(_ pointList: [MKLoRaSwiftScanTimePointModel]) -> Bool {
        var success = false
        let dataList: [MKAISwiftScanTimePointProtocol] = pointList.map {
            MKAISwiftTimePoint(hour: $0.hour, minuteGear: $0.minuteGear)
        }
        MKAISwiftInterface.ai_configTimingScanTimingReportReportTimePoint(dataList, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKLoRaSwiftTimingReportPageProtocol

    /// 扫描/上报时间点分钟档位仅支持00/10/20/30/40/50
    public func timePointMinuteGearList() -> [String]? {
        ["00", "10", "20", "30", "40", "50"]
    }

    // MARK: - private method

    private func validParams() -> Bool {
        if !MKValid.isStringValid(duration) || (Int(duration) ?? 0) < 3 || (Int(duration) ?? 0) > 65535 {
            return false
        }
        return true
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "timingModeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}

/// SDK 时间点协议适配（基础库使用 `MKLoRaSwiftScanTimePointModel`）
private final class MKAISwiftTimePoint: MKAISwiftScanTimePointProtocol {

    var hour: Int = 0

    var minuteGear: Int = 0

    init(hour: Int, minuteGear: Int) {
        self.hour = hour
        self.minuteGear = minuteGear
    }
}
