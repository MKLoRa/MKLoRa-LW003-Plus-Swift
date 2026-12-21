//
//  MKAISwiftDeviceInfoModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 设备信息页面数据模型（对应 OC `MKAIDeviceInfoModel`）
public class MKAISwiftDeviceInfoModel: NSObject, MKLoRaSwiftDeviceInfoPageProtocol {

    /// 软件版本
    public var software: String = ""

    /// 固件版本
    public var firmware: String = ""

    /// 硬件版本
    public var hardware: String = ""

    /// 电池电压
    public var battery: String = ""

    /// mac地址
    public var macAddress: String = ""

    /// 产品型号
    public var productMode: String = ""

    /// 厂商信息
    public var manu: String = ""

    public var beaconContent: Int = 0

    public var uidContent: Int = 0

    public var urlContent: Int = 0

    public var tlmContent: Int = 0

    public var bxpBeaconContent: Int = 0

    public var bxpDeviceInfoContent: Int = 0

    public var bxpAccContent: Int = 0

    public var bxpTHContent: Int = 0

    public var bxpBtnContent: Int = 0

    public var bxpTSContent: Int = 0

    public var bxpTofContent: Int = 0

    public var bxpPirContent: Int = 0

    public var otherContent: Int = 0

    private let readQueue = DispatchQueue(label: "deviceInfoParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftDeviceInfoPageProtocol

    /// 电池电压（对齐 OC 的 voltage setter/getter，内部使用 battery）
    public var voltage: String {
        get { battery }
        set { battery = newValue }
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readBatteryPower() {
                self.operationFailedBlock(with: "Read battery power error", block: failedBlock)
                return
            }
            if !self.readMacAddress() {
                self.operationFailedBlock(with: "Read mac address error", block: failedBlock)
                return
            }
            if !self.readDeviceModel() {
                self.operationFailedBlock(with: "Read device model error", block: failedBlock)
                return
            }
            if !self.readSoftware() {
                self.operationFailedBlock(with: "Read software error", block: failedBlock)
                return
            }
            if !self.readHardware() {
                self.operationFailedBlock(with: "Read hardware error", block: failedBlock)
                return
            }
            if !self.readFirmware() {
                self.operationFailedBlock(with: "Read firmware error", block: failedBlock)
                return
            }
            if !self.readManu() {
                self.operationFailedBlock(with: "Read manu error", block: failedBlock)
                return
            }
            if !self.readBeaconContent() {
                self.operationFailedBlock(with: "Read Beacon Content Error", block: failedBlock)
                return
            }
            if !self.readUIDContent() {
                self.operationFailedBlock(with: "Read UID Content Error", block: failedBlock)
                return
            }
            if !self.readURLContent() {
                self.operationFailedBlock(with: "Read URL Content Error", block: failedBlock)
                return
            }
            if !self.readTLMContent() {
                self.operationFailedBlock(with: "Read TLM Content Error", block: failedBlock)
                return
            }
            if !self.readBXPBeaconContent() {
                self.operationFailedBlock(with: "Read BXPBeacon Content Error", block: failedBlock)
                return
            }
            if !self.readBXPDeviceInfoContent() {
                self.operationFailedBlock(with: "Read BXPDeviceInfo Content Error", block: failedBlock)
                return
            }
            if !self.readBXPACCContent() {
                self.operationFailedBlock(with: "Read BXPACC Content Error", block: failedBlock)
                return
            }
            if !self.readBXPTHContent() {
                self.operationFailedBlock(with: "Read BXPTH Content Error", block: failedBlock)
                return
            }
            if !self.readBXPButtonContent() {
                self.operationFailedBlock(with: "Read BXPButton Content Error", block: failedBlock)
                return
            }
            if !self.readBXPTagContent() {
                self.operationFailedBlock(with: "Read BXPTag Content Error", block: failedBlock)
                return
            }
            if !self.readBXPTofContent() {
                self.operationFailedBlock(with: "Read MK-Tof Content Error", block: failedBlock)
                return
            }
            if !self.readBXPPirContent() {
                self.operationFailedBlock(with: "Read MK-Pir Content Error", block: failedBlock)
                return
            }
            if !self.readOtherContent() {
                self.operationFailedBlock(with: "Read Other Content Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func deviceInfoPageVoltageDisplayText() -> String? {
        if battery.isEmpty {
            return ""
        }
        return battery + "V"
    }

    public func deviceInfoPageShouldObserveDFUNotification() -> Bool {
        true
    }

    public func deviceInfoPageStartDfuNotificationName() -> String? {
        "mk_ai_startDfuProcessNotification"
    }

    public var supportDecoderExport: Bool {
        true
    }

    // MARK: - interface

    private func readBatteryPower() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBatteryVoltage(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let battery = Int(MKValid.safeString(result?["voltage"])) ?? 0
            self.battery = String(format: "%.3f", Double(battery) * 0.001)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readMacAddress() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readMacAddress(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.macAddress = MKValid.safeString(result?["macAddress"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDeviceModel() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readDeviceModel(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.productMode = MKValid.safeString(result?["modeID"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readSoftware() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readSoftware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.software = MKValid.safeString(result?["software"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readFirmware() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFirmware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.firmware = MKValid.safeString(result?["firmware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readHardware() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readHardware(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.hardware = MKValid.safeString(result?["hardware"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readManu() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readManufacturer(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.manu = MKValid.safeString(result?["manufacturer"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.beaconContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUIDContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readUIDContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.uidContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readURLContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readURLContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.urlContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTLMContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTLMContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.tlmContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPBeaconContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPBeaconContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpBeaconContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPDeviceInfoContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPDeviceInfoContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpDeviceInfoContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPACCContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPACCContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpAccContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPTHContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPTHContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpTHContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPButtonContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPButtonContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpBtnContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPTagContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPTagContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpTSContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPTofContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPTofContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpTofContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBXPPirContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBXPPirContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.bxpPirContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readOtherContent() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readOtherTypeContent(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.otherContent = result?["content"] as? Int ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "deviceInformation",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
