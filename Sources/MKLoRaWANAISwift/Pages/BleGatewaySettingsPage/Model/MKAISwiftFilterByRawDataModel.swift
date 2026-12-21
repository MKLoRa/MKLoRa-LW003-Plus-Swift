//
//  MKAISwiftFilterByRawDataModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// Filter by Raw Data 页数据模型（对应 OC `MKAIFilterByRawDataModel`）
public class MKAISwiftFilterByRawDataModel: NSObject, MKLoRaSwiftFilterByRawDataPageProtocol {

    public var pageTitle: String? = "Filter by Raw Data"

    public var iBeacon: Bool = false

    public var uid: Bool = false

    public var url: Bool = false

    public var tlm: Bool = false

    public var bxpBeacon: Bool = false

    public var bxpDeviceInfo: Bool = false

    public var bxpAcc: Bool = false

    public var bxpTH: Bool = false

    public var bxpButton: Bool = false

    public var bxpTag: Bool = false

    public var pir: Bool = false

    public var tof: Bool = false

    public var nanoBeacon: Bool = false

    public var other: Bool = false

    private let readQueue = DispatchQueue(label: "FilterByRawDataQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    // MARK: - MKLoRaSwiftFilterByRawDataPageProtocol

    public func supportedRawDataTypesForSection2() -> [MKLoRaSwiftFilterByRawDataType] {
        [.bxpButton, .bxpTag, .pir, .tof, .nanoBeacon, .other]
    }

    public func pushFilterController(forRawType rawType: MKLoRaSwiftFilterByRawDataType,
                                     navController: UINavigationController?) {
        switch rawType {
        case .iBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKAISwiftFilterByBeaconModel()
            model.pageType = .beacon
            model.pageTitle = "iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneUID:
            let vc = MKLoRaSwiftFilterByUIDController()
            let model = MKAISwiftFilterByUIDModel()
            model.pageTitle = "Eddystone-UID Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneURL:
            let vc = MKLoRaSwiftFilterByURLController()
            let model = MKAISwiftFilterByURLModel()
            model.pageTitle = "Eddystone-URL Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .eddystoneTLM:
            let vc = MKLoRaSwiftFilterByTLMController()
            let model = MKAISwiftFilterByTLMModel()
            model.pageTitle = "Eddystone-TLM Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpBeacon:
            let vc = MKLoRaSwiftFilterByBeaconController()
            let model = MKAISwiftFilterByBeaconModel()
            model.pageType = .bxpBeacon
            model.pageTitle = "BXP-iBeacon Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpButton:
            let vc = MKLoRaSwiftFilterByBXPButtonController()
            let model = MKAISwiftFilterByBXPButtonModel()
            model.pageTitle = "BXP-Button Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .bxpTag:
            let vc = MKLoRaSwiftFilterByBXPTagController()
            let model = MKAISwiftFilterByBXPTagModel()
            model.pageTitle = "BXP-T&S"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .pir:
            let vc = MKLoRaSwiftFilterByPirController()
            let model = MKAISwiftFilterByPirModel()
            model.pageTitle = "MK-PIR Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .tof:
            let vc = MKLoRaSwiftFilterByTofController()
            let model = MKAISwiftFilterByTofModel()
            model.pageTitle = "MK-TOF Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .nanoBeacon:
            let vc = MKLoRaSwiftFilterByNanoController()
            let model = MKAISwiftFilterByNanoBeaconModel()
            model.pageTitle = "NanoBeacon Info Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        case .other:
            let vc = MKLoRaSwiftFilterByOtherController()
            let model = MKAISwiftFilterByOtherModel()
            model.pageTitle = "Other Type Filter"
            vc.pageProtocol = model
            navController?.pushViewController(vc, animated: true)
            return
        default:
            return
        }
    }

    /// 配置 BXP-Device Info 过滤开关
    public func configBXPDeviceInfoStatus(_ isOn: Bool,
                                          sucBlock: @escaping () -> Void,
                                          failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_configFilterByBXPDeviceInfoStatus(isOn, sucBlock: {
            self.bxpDeviceInfo = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-ACC 过滤开关
    public func configBXPAccStatus(_ isOn: Bool,
                                   sucBlock: @escaping () -> Void,
                                   failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_configBXPAccFilterStatus(isOn, sucBlock: {
            self.bxpAcc = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    /// 配置 BXP-T&H 过滤开关
    public func configBXPTHStatus(_ isOn: Bool,
                                  sucBlock: @escaping () -> Void,
                                  failedBlock: @escaping (NSError) -> Void) {
        MKAISwiftInterface.ai_configBXPTHFilterStatus(isOn, sucBlock: {
            self.bxpTH = isOn
            sucBlock()
        }, failedBlock: { error in
            failedBlock(error as NSError)
        })
    }

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readFilterByRawDataStatus() {
                self.operationFailedBlock(with: "Read Data Error", block: failedBlock)
                return
            }

            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - Private method

    private func readFilterByRawDataStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readFilterTypeStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.iBeacon = result?["iBeacon"] as? Bool ?? false
            self.uid = result?["uid"] as? Bool ?? false
            self.url = result?["url"] as? Bool ?? false
            self.tlm = result?["tlm"] as? Bool ?? false
            self.bxpBeacon = result?["bxp_beacon"] as? Bool ?? false
            self.bxpDeviceInfo = result?["bxp_deviceInfo"] as? Bool ?? false
            self.bxpAcc = result?["bxp_acc"] as? Bool ?? false
            self.bxpTH = result?["bxp_th"] as? Bool ?? false
            self.bxpButton = result?["bxp_button"] as? Bool ?? false
            self.bxpTag = result?["bxp_ts"] as? Bool ?? false
            self.pir = result?["bxp_pir"] as? Bool ?? false
            self.tof = result?["bxp_tof"] as? Bool ?? false
            self.other = result?["other"] as? Bool ?? false
            self.nanoBeacon = result?["nanoBeacon"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "FilterByRawDataParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }
}
