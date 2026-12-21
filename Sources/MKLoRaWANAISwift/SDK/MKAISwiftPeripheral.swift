//
//  MKAISwiftPeripheral.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 外设封装，实现 `MKSwiftBlePeripheralProtocol`
public final class MKAISwiftPeripheral: NSObject, MKSwiftBlePeripheralProtocol, @unchecked Sendable {

    private let _peripheral: CBPeripheral

    public var peripheral: CBPeripheral { _peripheral }

    public init(peripheral: CBPeripheral) {
        self._peripheral = peripheral
        super.init()
    }

    public func discoverServices() {
        let services = [CBUUID(string: "180A"),   // 厂商信息
                        CBUUID(string: "AA00")]   // 自定义
        _peripheral.discoverServices(services)
    }

    public func discoverCharacteristics() {
        guard let services = _peripheral.services else { return }
        for service in services {
            if service.uuid == CBUUID(string: "180A") {
                _peripheral.discoverCharacteristics([], for: service)
            } else if service.uuid == CBUUID(string: "AA00") {
                _peripheral.discoverCharacteristics([], for: service)
            }
        }
    }

    public func updateCharacter(with service: CBService) {
        _peripheral.mk_ai_updateCharacter(with: service)
    }

    public func updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        _peripheral.mk_ai_updateCurrentNotifySuccess(characteristic)
    }

    public var connectSuccess: Bool {
        _peripheral.mk_ai_connectSuccess()
    }

    public func setNil() {
        _peripheral.mk_ai_setNil()
    }
}
