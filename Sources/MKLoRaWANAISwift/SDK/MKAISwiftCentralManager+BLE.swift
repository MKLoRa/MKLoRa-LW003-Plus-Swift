//
//  MKAISwiftCentralManager+BLE.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

// MARK: - MKSwiftBleScanProtocol
extension MKAISwiftCentralManager {

    public func centralManagerDiscoverPeripheral(_ peripheral: CBPeripheral,
                                                 advertisementData: MKBleAdvInfo) {
        let dataModel = parseModel(with: advertisementData, peripheral: peripheral)
        guard !dataModel.isEmpty else {
            return
        }
        if Thread.isMainThread {
            delegate?.mk_ai_receiveDevice(dataModel)
        } else {
            DispatchQueue.main.async { [weak self] in
                self?.delegate?.mk_ai_receiveDevice(dataModel)
            }
        }
    }

    public func centralManagerStartScan() {
        logToLocal("开始扫描")
        delegate?.mk_ai_startScan()
    }

    public func centralManagerStopScan() {
        logToLocal("停止扫描")
        delegate?.mk_ai_stopScan()
    }

    private func parseModel(with advertisementData: MKBleAdvInfo,
                            peripheral: CBPeripheral) -> [String: Any] {
        guard advertisementData.rssi.intValue != 127,
              let serviceData = advertisementData.serviceData?[CBUUID(string: "AA1E")],
              serviceData.count == 16 else {
            return [:]
        }
        let content = MKSwiftBleSDKAdopter.hexStringFromData(serviceData)
        let hex = content as NSString

        var index = 0

        // 设备类型
        let deviceType = hex.substring(with: NSRange(location: index, length: 2))
        index += 2

        // mac 地址
        let tempMac = hex.substring(with: NSRange(location: index, length: 12)).uppercased() as NSString
        let macAddress = String(format: "%@:%@:%@:%@:%@:%@",
                                tempMac.substring(with: NSRange(location: 0, length: 2)),
                                tempMac.substring(with: NSRange(location: 2, length: 2)),
                                tempMac.substring(with: NSRange(location: 4, length: 2)),
                                tempMac.substring(with: NSRange(location: 6, length: 2)),
                                tempMac.substring(with: NSRange(location: 8, length: 2)),
                                tempMac.substring(with: NSRange(location: 10, length: 2)))
        index += 12

        // 是否处于低电状态
        let lowPower = hex.substring(with: NSRange(location: index, length: 2)) == "01"
        index += 2

        // 电量
        let battery = MKSwiftBleSDKAdopter.getDecimalStringWithHex(content,
                                                                   range: NSRange(location: index, length: 2))
        index += 2

        // 电压
        let voltage = String(format: "%.3f",
                             Double(MKSwiftBleSDKAdopter.getDecimalWithHex(content,
                                                                          range: NSRange(location: index, length: 4))) * 0.001)
        index += 4

        // 连接是否需要密码
        let needPassword = hex.substring(with: NSRange(location: index, length: 2)) == "01"
        index += 2

        // 温度
        let tempValue = hex.substring(with: NSRange(location: index, length: 4))
        var temperature = tempValue
        if tempValue != "ffff" {
            temperature = String(format: "%.2f",
                                 Double(MKSwiftBleSDKAdopter.signedHexTurnToInt(tempValue)) * 0.01)
        }
        index += 4

        // 湿度
        let humidityValue = hex.substring(with: NSRange(location: index, length: 4))
        var humidity = humidityValue
        if humidityValue != "ffff" {
            humidity = String(format: "%.2f",
                              Double(MKSwiftBleSDKAdopter.getDecimalWithHex(humidityValue,
                                                                           range: NSRange(location: 0, length: humidityValue.count))) * 0.01)
        }

        logToLocal("扫描到设备:" + content)

        var resultDic: [String: Any] = [
            "rssi": advertisementData.rssi,
            "peripheral": peripheral,
            "deviceName": advertisementData.localName ?? "",
            "deviceType": deviceType,
            "lowPower": lowPower,
            "battery": battery,
            "voltage": voltage,
            "needPassword": needPassword,
            "temperature": temperature,
            "humidity": humidity,
            "macAddress": macAddress,
        ]
        if let connectable = advertisementData.isConnectable {
            resultDic["connectable"] = connectable
        }
        if let txPower = advertisementData.txPowerLevel {
            resultDic["txPower"] = txPower
        }
        return resultDic
    }
}

// MARK: - MKSwiftBleCentralManagerStateProtocol
extension MKAISwiftCentralManager {

    public func centralManagerStateChanged(_ state: MKSwiftCentralManagerState) {
        logToLocal("蓝牙中心改变:\(state == .enable ? 1 : 0)")
        NotificationCenter.default.post(name: .mk_ai_centralManagerStateChangedNotification, object: nil)
    }

    public func peripheralConnectStateChanged(_ state: MKSwiftPeripheralConnectState) {
        // 连接成功的判断必须是发送密码成功之后
        switch state {
        case .unknown:
            connectStatus = .unknow
        case .connecting:
            connectStatus = .connecting
        case .connectedFailed:
            connectStatus = .connectedFailed
        case .disconnect:
            connectStatus = .disconnect
        case .connected:
            break
        }
        logToLocal("连接状态发生改变:\(connectStatus.rawValue)")
        NotificationCenter.default.post(name: .mk_ai_peripheralConnectStateChangedNotification, object: nil)
    }
}

// MARK: - 数据收发回调
extension MKAISwiftCentralManager {

    public func peripheral(_ peripheral: CBPeripheral,
                           didUpdateValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("+++++++++++++++++接收数据出错")
            return
        }
        guard let value = characteristic.value else { return }
        if characteristic.uuid != CBUUID(string: "AA04") {
            // 非日志
            saveToLogData(MKSwiftBleSDKAdopter.hexStringFromData(value), appToDevice: false)
        }
        if characteristic.uuid == CBUUID(string: "AA01") {
            // 引起设备断开连接的类型
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value) as NSString
            guard content.length >= 12 else { return }
            NotificationCenter.default.post(name: .mk_ai_deviceDisconnectTypeNotification,
                                            object: nil,
                                            userInfo: ["type": content.substring(with: NSRange(location: 10, length: 2))])
            return
        }
        if characteristic.uuid == CBUUID(string: "AA04") {
            // 日志
            guard let content = String(data: value, encoding: .utf8), !content.isEmpty else { return }
            saveToLogData(content, appToDevice: false)
            logDelegate?.mk_ai_receiveLog(content)
            return
        }
        if characteristic.uuid == CBUUID(string: "AA05") {
            // 设备存储的数据
            let content = MKSwiftBleSDKAdopter.hexStringFromData(value)
            guard !content.isEmpty else { return }
            dataDelegate?.mk_ai_receiveStorageData(content)
            return
        }
    }

    public func peripheral(_ peripheral: CBPeripheral,
                           didWriteValueFor characteristic: CBCharacteristic,
                           error: Error?) {
        if error != nil {
            logToLocal("发送数据出错")
        }
    }
}
