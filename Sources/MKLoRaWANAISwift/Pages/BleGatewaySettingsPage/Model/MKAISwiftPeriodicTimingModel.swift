//
//  MKAISwiftPeriodicTimingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定期扫描&定时上报页数据模型（对应 OC `MKAIPeriodicTimingModel`）
public class MKAISwiftPeriodicTimingModel: NSObject, MKLoRaSwiftPeriodicTimingPageProtocol {

    public var duration: String = ""

    public var interval: String = ""

    public var pointList: [MKLoRaSwiftScanTimePointModel] = []

    private let readQueue = DispatchQueue(label: "scanTimingQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftPeriodicTimingPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readPeriodicScanTimingReport() {
                self.operationFailedBlock(with: "Read Scan Params Error", block: failedBlock)
                return
            }

            if !self.readScanTimePoint() {
                self.operationFailedBlock(with: "Read Scan Time Point Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftScanTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configScanTimePoint(pointList) {
                self.operationFailedBlock(with: "Config Scan Time Point Error", block: failedBlock)
                return
            }

            if !self.configPeriodicScanTimingReport() {
                self.operationFailedBlock(with: "Config Scan Params Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readPeriodicScanTimingReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPeriodicScanTimingReportParams(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = MKValid.safeString(result?["interval"])
            self.duration = MKValid.safeString(result?["duration"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPeriodicScanTimingReport() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configPeriodicScanTimingReportDuration(Int(duration) ?? 0,
                                                                    interval: Int(interval) ?? 0,
                                                                    sucBlock: {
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
        MKAISwiftInterface.ai_readPeriodicScanTimingReportReportTimePoint(sucBlock: { returnData in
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
            self.pointList = tempList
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
        MKAISwiftInterface.ai_configPeriodicScanTimingReportReportTimePoint(dataList, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - MKLoRaSwiftPeriodicTimingPageProtocol

    /// 扫描时间点分钟档位仅支持00/10/20/30/40/50
    public func timePointMinuteGearList() -> [String]? {
        ["00", "10", "20", "30", "40", "50"]
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "scanTimingParams",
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
