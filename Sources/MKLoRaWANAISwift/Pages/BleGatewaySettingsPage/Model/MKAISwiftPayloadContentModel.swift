//
//  MKAISwiftPayloadContentModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKLoRaSwiftCommonModule

/// 负载内容选择页数据模型（对应 OC `MKAIPayloadContentModel`）
public class MKAISwiftPayloadContentModel: NSObject, MKLoRaSwiftPayloadContentPageProtocol {

    public func beaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBeaconContentController()
        vc.pageProtocol = MKAISwiftBeaconContentModel()
        return vc
    }

    public func uidContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftUIDContentController()
        vc.pageProtocol = MKAISwiftUIDContentModel()
        return vc
    }

    public func urlContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftURLContentController()
        vc.pageProtocol = MKAISwiftURLContentModel()
        return vc
    }

    public func tlmContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftTLMContentController()
        vc.pageProtocol = MKAISwiftTLMContentModel()
        return vc
    }

    public func bxpBeaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPBeaconContentController()
        vc.pageProtocol = MKAISwiftBXPBeaconContentModel()
        return vc
    }

    public func bxpInfoContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPInfoContentController()
        vc.pageProtocol = MKAISwiftBXPInfoContentModel()
        return vc
    }

    public func bxpAccContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPAccContentController()
        vc.pageProtocol = MKAISwiftBXPAccContentModel()
        return vc
    }

    public func bxpTHContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPTHContentController()
        vc.pageProtocol = MKAISwiftBXPTHContentModel()
        return vc
    }

    public func bxpButtonContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPButtonContentController()
        vc.pageProtocol = MKAISwiftBXPButtonContentModel()
        return vc
    }

    public func bxpTagContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftBXPTagContentController()
        vc.pageProtocol = MKAISwiftBXPTagContentModel()
        return vc
    }

    public func otherContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftOtherTypeContentController()
        vc.pageProtocol = MKAISwiftOtherTypeContentModel()
        return vc
    }

    public func tofContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftTofContentController()
        vc.pageProtocol = MKAISwiftBXPTofContentModel()
        return vc
    }

    public func pirContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftPirContentController()
        vc.pageProtocol = MKAISwiftBXPPirContentModel()
        return vc
    }

    public func nanoBeaconContentViewController() -> UIViewController? {
        let vc = MKLoRaSwiftNanoBeaconContentController()
        vc.pageProtocol = MKAISwiftNanoBeaconContentModel()
        return vc
    }

    public func payloadContentPageShowNanoBeacon() -> Bool {
        true
    }
}
