//
//  MKAISwiftBXPButtonContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// BXP-Button 广播内容数据模型（对应 OC `MKAIBXPButtonContentModel`）
public class MKAISwiftBXPButtonContentModel: NSObject,
    MKAISwiftBXPButtonContentProtocol,
    MKLoRaSwiftBXPButtonContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var frameType: Bool = false

    public var statusFlag: Bool = false

    public var triggerCount: Bool = false

    public var deviceID: Bool = false

    public var firmwareType: Bool = false

    public var deviceName: Bool = false

    public var fullScale: Bool = false

    public var motionThreshold: Bool = false

    public var axisData: Bool = false

    public var temperature: Bool = false

    public var rangingData: Bool = false

    public var battery: Bool = false

    public var txPower: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    private let readQueue = DispatchQueue(label: "BXPButtonContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBXPButtonContent() {
                self.operationFailedBlock(with: "Read BXPButton Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configBXPButtonContent() {
                self.operationFailedBlock(with: "Config BXPButton Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readBXPButtonContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPButtonContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.triggerCount = result?["triggerCount"] as? Bool ?? false
            self.deviceID = result?["deviceID"] as? Bool ?? false
            self.firmwareType = result?["firmwareType"] as? Bool ?? false
            self.deviceName = result?["deviceName"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.axisData = result?["axisData"] as? Bool ?? false
            self.txPower = result?["txPower"] as? Bool ?? false
            self.rangingData = result?["rangingData"] as? Bool ?? false
            self.frameType = result?["frameType"] as? Bool ?? false
            self.battery = result?["battery"] as? Bool ?? false
            self.statusFlag = result?["statusFlag"] as? Bool ?? false
            self.fullScale = result?["fullScale"] as? Bool ?? false
            self.motionThreshold = result?["motionThreshold"] as? Bool ?? false
            self.axisData = result?["axisData"] as? Bool ?? false
            self.advertising = result?["advertising"] as? Bool ?? false
            self.response = result?["response"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBXPButtonContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBXPButtonContent(self, sucBlock: {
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
            let error = NSError(domain: "BXPButtonContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
