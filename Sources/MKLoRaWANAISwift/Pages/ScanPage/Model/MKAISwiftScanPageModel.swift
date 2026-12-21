//
//  MKAISwiftScanPageModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation
@preconcurrency import CoreBluetooth

/// 扫描页面设备数据模型（对应 OC `MKAIScanPageModel`）
public class MKAISwiftScanPageModel: NSObject {

    /// 当前 model 所在的 row
    public var index: Int = 0

    public var rssi: Int = 0

    public var peripheral: CBPeripheral?

    public var deviceName: String = ""

    /// 设备类型 @"00":LW003 Plus-A    @"10":LW003 Plus-B
    public var deviceType: String = ""

    public var macAddress: String = ""

    /// 是否是低电状态
    public var lowPower: Bool = false

    /// 电池百分比
    public var battery: String = ""

    /// 电压，V
    public var voltage: String = ""

    /// 是否需要密码连接
    public var needPassword: Bool = false

    /// 温度,C
    public var temperature: String = ""

    /// 湿度,%
    public var humidity: String = ""

    /// 是否可连接
    public var connectable: Bool = false

    public var txPower: Int?

    /// cell 上面显示的时间
    public var scanTime: String = ""

    /// 上一次扫描到的时间
    public var lastScanDate: String = ""

    /// 扫描到的设备字典转 model（对应 OC `mk_modelWithJSON:`）
    public class func mk_modelWithJSON(_ dictionary: [String: Any]) -> MKAISwiftScanPageModel {
        let dataModel = MKAISwiftScanPageModel()
        dataModel.rssi = dictionary.mk_integerValue(forKey: "rssi", default: 0)
        dataModel.peripheral = dictionary["peripheral"] as? CBPeripheral
        dataModel.deviceName = dictionary.mk_stringValue(forKey: "deviceName", default: "") ?? ""
        dataModel.deviceType = dictionary.mk_stringValue(forKey: "deviceType", default: "") ?? ""
        dataModel.macAddress = dictionary.mk_stringValue(forKey: "macAddress", default: "") ?? ""
        dataModel.lowPower = dictionary.mk_boolValue(forKey: "lowPower", default: false)
        dataModel.battery = dictionary.mk_stringValue(forKey: "battery", default: "") ?? ""
        dataModel.voltage = dictionary.mk_stringValue(forKey: "voltage", default: "") ?? ""
        dataModel.needPassword = dictionary.mk_boolValue(forKey: "needPassword", default: false)
        dataModel.temperature = dictionary.mk_stringValue(forKey: "temperature", default: "") ?? ""
        dataModel.humidity = dictionary.mk_stringValue(forKey: "humidity", default: "") ?? ""
        dataModel.connectable = dictionary.mk_boolValue(forKey: "connectable", default: false)
        dataModel.txPower = dictionary.mk_integerValue(forKey: "txPower", default: 0)
        return dataModel
    }
}
