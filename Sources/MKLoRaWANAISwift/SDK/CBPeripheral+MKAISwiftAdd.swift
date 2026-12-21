//
//  CBPeripheral+MKAISwiftAdd.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

// MARK: - 关联对象 key

private var mk_ai_manufacturerKey: UInt8 = 0
private var mk_ai_seriesNumberKey: UInt8 = 0
private var mk_ai_deviceModelKey: UInt8 = 0
private var mk_ai_hardwareKey: UInt8 = 0
private var mk_ai_softwareKey: UInt8 = 0
private var mk_ai_firmwareKey: UInt8 = 0

private var mk_ai_passwordKey: UInt8 = 0
private var mk_ai_disconnectTypeKey: UInt8 = 0
private var mk_ai_customKey: UInt8 = 0
private var mk_ai_storageDataKey: UInt8 = 0
private var mk_ai_logKey: UInt8 = 0

private var mk_ai_passwordNotifySuccessKey: UInt8 = 0
private var mk_ai_disconnectTypeNotifySuccessKey: UInt8 = 0
private var mk_ai_customNotifySuccessKey: UInt8 = 0

// MARK: - CBPeripheral + AI 特征管理

public extension CBPeripheral {

    // MARK: - 系统信息特征

    /// R
    var mk_ai_manufacturer: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_manufacturerKey) as? CBCharacteristic
    }

    /// R
    var mk_ai_deviceModel: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_deviceModelKey) as? CBCharacteristic
    }

    /// R
    var mk_ai_seriesNumber: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_seriesNumberKey) as? CBCharacteristic
    }

    /// R
    var mk_ai_hardware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_hardwareKey) as? CBCharacteristic
    }

    /// R
    var mk_ai_software: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_softwareKey) as? CBCharacteristic
    }

    /// R
    var mk_ai_firmware: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_firmwareKey) as? CBCharacteristic
    }

    // MARK: - custom

    /// W/N
    var mk_ai_password: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_passwordKey) as? CBCharacteristic
    }

    /// N
    var mk_ai_disconnectType: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_disconnectTypeKey) as? CBCharacteristic
    }

    /// W/N
    var mk_ai_custom: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_customKey) as? CBCharacteristic
    }

    /// N
    var mk_ai_storageData: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_storageDataKey) as? CBCharacteristic
    }

    /// N
    var mk_ai_log: CBCharacteristic? {
        objc_getAssociatedObject(self, &mk_ai_logKey) as? CBCharacteristic
    }

    // MARK: - 特征更新

    /// 发现服务后，更新对应服务下的特征
    func mk_ai_updateCharacter(with service: CBService) {
        guard let characteristicList = service.characteristics else { return }
        if service.uuid == CBUUID(string: "180A") {
            // 设备信息
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "2A24"):
                    objc_setAssociatedObject(self, &mk_ai_deviceModelKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A25"):
                    objc_setAssociatedObject(self, &mk_ai_seriesNumberKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A26"):
                    objc_setAssociatedObject(self, &mk_ai_firmwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A27"):
                    objc_setAssociatedObject(self, &mk_ai_hardwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A28"):
                    objc_setAssociatedObject(self, &mk_ai_softwareKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "2A29"):
                    objc_setAssociatedObject(self, &mk_ai_manufacturerKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
        if service.uuid == CBUUID(string: "AA00") {
            // 自定义
            for characteristic in characteristicList {
                switch characteristic.uuid {
                case CBUUID(string: "AA00"):
                    objc_setAssociatedObject(self, &mk_ai_passwordKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA01"):
                    objc_setAssociatedObject(self, &mk_ai_disconnectTypeKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA02"):
                    objc_setAssociatedObject(self, &mk_ai_customKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    setNotifyValue(true, for: characteristic)
                case CBUUID(string: "AA04"):
                    objc_setAssociatedObject(self, &mk_ai_logKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                case CBUUID(string: "AA05"):
                    objc_setAssociatedObject(self, &mk_ai_storageDataKey, characteristic, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                default:
                    break
                }
            }
            return
        }
    }

    /// 监听通知成功的回调
    func mk_ai_updateCurrentNotifySuccess(_ characteristic: CBCharacteristic) {
        switch characteristic.uuid {
        case CBUUID(string: "AA00"):
            objc_setAssociatedObject(self, &mk_ai_passwordNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA01"):
            objc_setAssociatedObject(self, &mk_ai_disconnectTypeNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        case CBUUID(string: "AA02"):
            objc_setAssociatedObject(self, &mk_ai_customNotifySuccessKey, true, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        default:
            break
        }
    }

    /// 是否已经可以正常通信
    func mk_ai_connectSuccess() -> Bool {
        let customSuccess = (objc_getAssociatedObject(self, &mk_ai_customNotifySuccessKey) as? Bool) ?? false
        let passwordSuccess = (objc_getAssociatedObject(self, &mk_ai_passwordNotifySuccessKey) as? Bool) ?? false
        let disconnectTypeSuccess = (objc_getAssociatedObject(self, &mk_ai_disconnectTypeNotifySuccessKey) as? Bool) ?? false
        guard customSuccess, passwordSuccess, disconnectTypeSuccess else {
            return false
        }
        guard mk_ai_manufacturer != nil,
              mk_ai_deviceModel != nil,
              mk_ai_hardware != nil,
              mk_ai_software != nil,
              mk_ai_firmware != nil else {
            return false
        }
        guard mk_ai_password != nil,
              mk_ai_disconnectType != nil,
              mk_ai_custom != nil,
              mk_ai_log != nil,
              mk_ai_storageData != nil else {
            return false
        }
        return true
    }

    /// 断开连接后清空缓存的特征
    func mk_ai_setNil() {
        objc_setAssociatedObject(self, &mk_ai_manufacturerKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_seriesNumberKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_deviceModelKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_hardwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_softwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_firmwareKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ai_passwordKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_disconnectTypeKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_customKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_storageDataKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_logKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)

        objc_setAssociatedObject(self, &mk_ai_passwordNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_disconnectTypeNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        objc_setAssociatedObject(self, &mk_ai_customNotifySuccessKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
}
