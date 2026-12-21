//
//  MKAISwiftNanoBeaconContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// NanoBeacon 广播内容数据模型（对应 OC `MKAINanoBeaconContentModel`）
public class MKAISwiftNanoBeaconContentModel: NSObject,
    MKAISwiftNanoBeaconProtocol,
    MKLoRaSwiftNanoBeaconContentPageProtocol {

    /// YES:Report.     NO:Not Reported.
    public var macAddress: Bool = false

    public var rssi: Bool = false

    public var timestamp: Bool = false

    public var mfgID: Bool = false

    public var advType: Bool = false

    public var voltage: Bool = false

    public var temperature: Bool = false

    public var secCnt: Bool = false

    public var triggerStatus: Bool = false

    public var advertising: Bool = false

    public var response: Bool = false

    private let readQueue = DispatchQueue(label: "MKTofContentQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public func contentPageShowExtendedFields() -> Bool {
        true
    }

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readNanoBeaconContent() {
                self.operationFailedBlock(with: "Read NanoBeacon Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.configNanoBeaconContent() {
                self.operationFailedBlock(with: "Config NanoBeacon Content Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - private method

    private func readNanoBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readNanoBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = result?["macAddress"] as? Bool ?? false
            self.rssi = result?["rssi"] as? Bool ?? false
            self.timestamp = result?["timestamp"] as? Bool ?? false
            self.mfgID = result?["mfgID"] as? Bool ?? false
            self.advType = result?["advType"] as? Bool ?? false
            self.voltage = result?["voltage"] as? Bool ?? false
            self.temperature = result?["temperature"] as? Bool ?? false
            self.secCnt = result?["secCnt"] as? Bool ?? false
            self.triggerStatus = result?["triggerStatus"] as? Bool ?? false
            self.advertising = result?["advertising"] as? Bool ?? false
            self.response = result?["response"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNanoBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configNanoBeaconContent(self, sucBlock: {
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
            let error = NSError(domain: "MKTofContent",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
