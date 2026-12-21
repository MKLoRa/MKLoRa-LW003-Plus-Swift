//
//  MKAISwiftUpdateModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation
import CoreBluetooth

import MKLoRaSwiftCommonModule

/// 固件升级页面数据模型（对应 OC `MKAIUpdateModel`）
public class MKAISwiftUpdateModel: NSObject, MKLoRaSwiftUpdatePageProtocol {

    // MARK: - MKLoRaSwiftUpdatePageProtocol

    public func mk_lora_update_useDFUWapper() -> Bool {
        false
    }

    public func mk_lora_update_peripheral() -> CBPeripheral? {
        MKAISwiftCentralManager.shared.peripheral()
    }

    public func mk_lora_update_startDfuNotificationName() -> String? {
        "mk_ai_startDfuProcessNotification"
    }

    public func mk_lora_update_centralManagerDealloc() {
        MKAISwiftCentralManager.sharedDealloc()
    }

    public func mk_lora_update_cleanUpAfterUpdate() {
        MKAISwiftCentralManager.sharedDealloc()
        NotificationCenter.default.post(name: .mk_ai_centralDeallocNotification, object: nil)
    }
}
