//
//  MKAISwiftTimingReportSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 定时上报时间点（对应 OC `MKAITimingReportSettingTimePointModel`）
public class MKAISwiftTimingReportSettingTimePointModel: NSObject, MKAISwiftTimingModeReportingTimePointProtocol {

    /// 0~23
    public var hour: Int = 0

    /// 0 ~ 59
    public var minuteGear: Int = 0
}

public class MKAISwiftTimingReportSettingModel: NSObject, MKLoRaSwiftTimingReportSettingPageProtocol {

    public var pointList: [MKLoRaSwiftTimingReportSettingTimePointModel] = []

    private let readQueue = DispatchQueue(label: "TimingReportSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftTimingReportSettingPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readTimingReportSettings() {
                self.operationFailedBlock(with: "Read Timing Report Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(pointList: [MKLoRaSwiftTimingReportSettingTimePointModel],
                           sucBlock: @escaping () -> Void,
                           failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configTimingReportSettings(pointList) {
                self.operationFailedBlock(with: "Config Timing Report Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readTimingReportSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTimingModeReportingTimePoint(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let pointList = result?["pointList"] as? [[String: Any]] ?? []
            var tempList: [MKLoRaSwiftTimingReportSettingTimePointModel] = []
            for params in pointList {
                let pointModel = MKLoRaSwiftTimingReportSettingTimePointModel()
                pointModel.hour = params["hour"] as? Int ?? Int(params["hour"] as? String ?? "0") ?? 0
                pointModel.minuteGear = params["minuteGear"] as? Int ?? Int(params["minuteGear"] as? String ?? "0") ?? 0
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

    private func configTimingReportSettings(_ pointList: [MKLoRaSwiftTimingReportSettingTimePointModel]) -> Bool {
        var tempList: [MKAISwiftTimingModeReportingTimePointProtocol] = []
        for model in pointList {
            let pointModel = MKAISwiftTimingReportSettingTimePointModel()
            pointModel.hour = model.hour
            pointModel.minuteGear = model.minuteGear
            tempList.append(pointModel)
        }
        var success = false
        MKAISwiftInterface.ai_configTimingModeReportingTimePoint(tempList, sucBlock: {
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
            let error = NSError(domain: "TimingReportSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
