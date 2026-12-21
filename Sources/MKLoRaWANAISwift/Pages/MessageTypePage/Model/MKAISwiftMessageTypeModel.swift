//
//  MKAISwiftMessageTypeModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKBaseSwiftModule

public class MKAISwiftMessageTypeModel: NSObject {

    public var deviceInfoPayload: Int = 0

    public var deviceInfoMaxRetransmission: Int = 0

    public var heartbeatPayload: Int = 0

    public var heartbeatMaxRetransmission: Int = 0

    public var lowPowerPayload: Int = 0

    public var lowPowerMaxRetransmission: Int = 0

    public var eventPayload: Int = 0

    public var eventMaxRetransmission: Int = 0

    public var positionType: Int = 0

    public var positionMaxTimes: Int = 0

    public var gpsLimitType: Int = 0

    public var gpsLimitMaxTimes: Int = 0

    public var beaconPayload: Int = 0

    public var beaconMaxRetransmission: Int = 0

    public var alarmPayload: Int = 0

    public var alarmMaxRetransmission: Int = 0

    public var gatewayPayload: Int = 0

    public var gatewayMaxRetransmission: Int = 0

    private let readQueue = DispatchQueue(label: "MessageTypeQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - interface

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.readBeaconMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Beacon Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readEventMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Event Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readDeviceInfoMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Device Info Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readHeartbeatMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Device Info Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readLowPowerMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Low-Power Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readAlarmMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Alarm Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readPositionMessageTypeSettings() {
                self.operationFailedBlock(with: "Read Position Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.readGPSLimitMessageTypeSettings() {
                self.operationFailedBlock(with: "Read GPS Limit Message Type Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (Error) -> Void) {
        readQueue.async {
            if !self.configBeaconMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Beacon Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configEventMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Event Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configDeviceInfoMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Device Info Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configHeartbeatMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Device Info Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configLowPowerMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Low-Power Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configAlarmMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Alarm Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configPositionMessageTypeSettings() {
                self.operationFailedBlock(with: "Config Position Message Type Settings Error", block: failedBlock)
                return
            }
            if !self.configGPSLimitMessageTypeSettings() {
                self.operationFailedBlock(with: "Config GPS Limit Message Type Settings Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readBeaconMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBeaconMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.beaconPayload = self.payloadTypeValue(result)
            self.beaconMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: beaconPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configBeaconPayloadType(messageType,
                                                      maxRetransmissionTimes: beaconMaxRetransmission + 1,
                                                      sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readEventMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readEventMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.eventPayload = self.payloadTypeValue(result)
            self.eventMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configEventMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: eventPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configEventPayloadType(messageType,
                                                     maxRetransmissionTimes: eventMaxRetransmission + 1,
                                                     sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceInfoMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readDeviceInfoMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.deviceInfoPayload = self.payloadTypeValue(result)
            self.deviceInfoMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDeviceInfoMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: deviceInfoPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configDeviceInfoPayloadType(messageType,
                                                          maxRetransmissionTimes: deviceInfoMaxRetransmission + 1,
                                                          sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHeartbeatMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readHeartbeatMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.heartbeatPayload = self.payloadTypeValue(result)
            self.heartbeatMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configHeartbeatMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: heartbeatPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configHeartbeatPayloadType(messageType,
                                                         maxRetransmissionTimes: heartbeatMaxRetransmission + 1,
                                                         sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readLowPowerMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLowPowerMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.lowPowerPayload = self.payloadTypeValue(result)
            self.lowPowerMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configLowPowerMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: lowPowerPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configLowPowerPayloadType(messageType,
                                                        maxRetransmissionTimes: lowPowerMaxRetransmission + 1,
                                                        sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAlarmMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readAlarmMessageType(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.alarmPayload = self.payloadTypeValue(result)
            self.alarmMaxRetransmission = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAlarmMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: alarmPayload) ?? .unconfirmed
        MKAISwiftInterface.ai_configAlarmPayloadType(messageType,
                                                     maxRetransmissionTimes: alarmMaxRetransmission + 1,
                                                     sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readPositionMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readPositioningPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.positionType = self.payloadTypeValue(result)
            self.positionMaxTimes = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configPositionMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: positionType) ?? .unconfirmed
        MKAISwiftInterface.ai_configPositioningPayloadType(messageType,
                                                           maxRetransmissionTimes: positionMaxTimes + 1,
                                                           sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readGPSLimitMessageTypeSettings() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readGPSLimitPayloadData(sucBlock: { returnData in
            success = true
            let result = self.resultDic(returnData)
            self.gpsLimitType = self.payloadTypeValue(result)
            self.gpsLimitMaxTimes = self.retransmissionValue(result)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configGPSLimitMessageTypeSettings() -> Bool {
        var success = false
        let messageType = MKAISwiftMessageType(rawValue: gpsLimitType) ?? .unconfirmed
        MKAISwiftInterface.ai_configGPSLimitPayloadType(messageType,
                                                        maxRetransmissionTimes: gpsLimitMaxTimes + 1,
                                                        sucBlock: {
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
            let error = NSError(domain: "MessageTypeParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func resultDic(_ returnData: Any) -> [String: Any] {
        (returnData as? [String: Any])?["result"] as? [String: Any] ?? [:]
    }

    /// 取信息包类型（AF/AI 回包为 payloadType，兼容 AE 系列的 type）
    private func payloadTypeValue(_ result: [String: Any]) -> Int {
        integerValue(result["payloadType"] ?? result["type"])
    }

    /// 取最大重传次数（AF/AI 回包为 number，兼容 AE 系列的 retransmissionTimes）
    private func retransmissionValue(_ result: [String: Any]) -> Int {
        integerValue(result["number"] ?? result["retransmissionTimes"]) - 1
    }

    private func integerValue(_ value: Any?) -> Int {
        if let number = value as? NSNumber {
            return number.intValue
        }
        return Int(MKValid.safeString(value)) ?? 0
    }
}
