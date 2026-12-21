//
//  MKAISwiftGpsFixSettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

public class MKAISwiftGpsFixSettingsModel: NSObject, MKLoRaSwiftGpsFixSettingsPageProtocol {

    /*
     0：No Report
     1：Periodic Report
     2：Timing Report
     3：Motion Report
     4:Report with BLE Payload
     */
    public var strategy: Int = 0

    public var timeout: String = ""

    public var pdop: String = ""

    public var gpsExtremeMode: Bool = false

    private let readQueue = DispatchQueue(label: "GPSFixFunctionSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftGpsFixSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readGpsFixStrategy() {
                self.operationFailedBlock(with: "Read Gps Fix Strategy Error", block: failedBlock)
                return
            }
            if !self.readTimeout() {
                self.operationFailedBlock(with: "Read Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.readPDOP() {
                self.operationFailedBlock(with: "Read PDOP Error", block: failedBlock)
                return
            }
            if !self.readGpsMode() {
                self.operationFailedBlock(with: "Read GPS Extreme Mode Error", block: failedBlock)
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
            if !self.configGpsFixStrategy() {
                self.operationFailedBlock(with: "Config Gps Fix Strategy Error", block: failedBlock)
                return
            }
            if !self.configTimeout() {
                self.operationFailedBlock(with: "Config Positioning Timeout Error", block: failedBlock)
                return
            }
            if !self.configPDOP() {
                self.operationFailedBlock(with: "Config PDOP Error", block: failedBlock)
                return
            }
            if !self.configGpsMode() {
                self.operationFailedBlock(with: "Config GPS Extreme Mode Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func gpsFixSettingsPageReportViewControllers() -> [UIViewController]? {
        let periodicVC = MKLoRaSwiftPeriodicReportSettingController()
        periodicVC.pageProtocol = MKAISwiftPeriodicReportSettingModel()

        let timingVC = MKLoRaSwiftTimingReportSettingController()
        timingVC.pageProtocol = MKAISwiftTimingReportSettingModel()

        let motionVC = MKLoRaSwiftMotionModeController()
        motionVC.pageProtocol = MKAISwiftMotionReportSettingModel()

        return [periodicVC, timingVC, motionVC]
    }

    public func gpsFixSettingsPageSaveIcon() -> UIImage? {
        MKAISwiftResource.icon(name: "ai_slotSaveIcon")
    }

    public func gpsFixSettingsPageNavTitleFont() -> UIFont? {
        MKFont.font(13)
    }

    // MARK: - interface

    private func readGpsFixStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readGpsFixStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.strategy = Int(result?["mode"] as? String ?? "0") ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsFixStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configGpsFixStrategy(MKAISwiftGpsFixStrategy(rawValue: strategy) ?? .noReport, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readGPSFixPositioningTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = result?["timeout"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configGPSFixPositioningTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPDOP() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readGPSFixPDOP(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.pdop = result?["pdop"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPDOP() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configGPSFixPDOP(Int(pdop) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGpsMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readGpsExtremeMode(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.gpsExtremeMode = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGpsMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configGPSExtremeMode(gpsExtremeMode, sucBlock: {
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
            let error = NSError(domain: "GeneralSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        guard MKValid.isStringValid(timeout),
              let timeoutValue = Int(timeout),
              timeoutValue >= 30,
              timeoutValue <= 600 else {
            return false
        }
        guard MKValid.isStringValid(pdop),
              let pdopValue = Int(pdop),
              pdopValue >= 5,
              pdopValue <= 100 else {
            return false
        }
        return true
    }
}
