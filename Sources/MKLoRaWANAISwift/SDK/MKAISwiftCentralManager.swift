//
//  MKAISwiftCentralManager.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation
@preconcurrency import CoreBluetooth

import MKSwiftBleModule

/// 中心管理器（对应 OC `MKAICentralManager`）
public final class MKAISwiftCentralManager: NSObject, MKSwiftBleCentralManagerProtocol, @unchecked Sendable {

    // MARK: - 单例

    private nonisolated(unsafe) static var _shared: MKAISwiftCentralManager?
    private static let sharedLock = NSLock()

    public static var shared: MKAISwiftCentralManager {
        sharedLock.lock()
        defer { sharedLock.unlock() }
        if let manager = _shared {
            return manager
        }
        let manager = MKAISwiftCentralManager()
        _shared = manager
        return manager
    }

    /// 销毁 `MKAISwiftCentralManager` 与 `MKSwiftBleBaseCentralManager` 单例。
    /// DFU 升级后需要销毁这两个单例再重新初始化。
    public static func sharedDealloc() {
        MKSwiftBleBaseCentralManager.singleDealloc()
        sharedLock.lock()
        _shared = nil
        sharedLock.unlock()
    }

    /// 销毁 `MKAISwiftCentralManager` 单例，并从 `MKSwiftBleBaseCentralManager` 的管理列表中移除。
    public static func removeFromCentralList() {
        MKSwiftBleBaseCentralManager.shared.removeCentralManager()
        sharedLock.lock()
        _shared = nil
        sharedLock.unlock()
    }

    // MARK: - Property

    public weak var delegate: MKAISwiftCentralManagerScanDelegate?

    public weak var dataDelegate: MKAISwiftStorageDataDelegate?

    public weak var logDelegate: MKAISwiftCentralManagerLogDelegate?

    /// 当前连接状态
    public internal(set) var connectStatus: MKAISwiftCentralConnectStatus = .unknow

    var password: String = ""
    var sucBlock: ((CBPeripheral) -> Void)?
    var failedBlock: ((Error) -> Void)?

    let logName = "mk_ai_bleLog"

    // MARK: - Init

    private override init() {
        super.init()
        logToLocal("MKAISwiftCentralManager初始化")
        MKSwiftBleBaseCentralManager.shared.configCentralManager(self)
    }

    // MARK: - Public method

    public func centralManager() -> CBCentralManager {
        MKSwiftBleBaseCentralManager.shared.centralManager
    }

    /// 当前连接的设备
    public func peripheral() -> CBPeripheral? {
        MKSwiftBleBaseCentralManager.shared.peripheral()
    }

    /// 当前蓝牙中心状态
    public func centralStatus() -> MKAISwiftCentralManagerStatus {
        (MKSwiftBleBaseCentralManager.shared.centralStatus == .enable) ? .enable : .unable
    }

    /// 开始扫描
    public func startScan() {
        MKSwiftBleBaseCentralManager.shared.scanForPeripherals(withServices: [CBUUID(string: "AA1E")], options: nil)
    }

    /// 停止扫描
    public func stopScan() {
        MKSwiftBleBaseCentralManager.shared.stopScan()
    }

    /// 连接设备
    /// - Parameters:
    ///   - peripheral: 外设
    ///   - password: 设备连接密码，8 位 ascii 码
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  password: String,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard let peripheral = peripheral else {
            operationFailed(MKAISwiftError.centralManager("Connect Failed"), block: failedBlock)
            return
        }
        guard password.count == 8, MKSwiftBleSDKAdopter.asciiString(password) else {
            operationFailed(MKAISwiftError.centralManager("The password should be 8 characters."), block: failedBlock)
            return
        }
        self.password = password
        connectPeripheral(peripheral, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    /// 连接设备（免密）
    public func connectPeripheral(_ peripheral: CBPeripheral?,
                                  sucBlock: @escaping (CBPeripheral) -> Void,
                                  failedBlock: @escaping (Error) -> Void) {
        guard let peripheral = peripheral else {
            operationFailed(MKAISwiftError.centralManager("Connect Failed"), block: failedBlock)
            return
        }
        self.password = ""
        connectPeripheral(peripheral, sucBlock: sucBlock, failedBlock: failedBlock)
    }

    public func disconnect() {
        MKSwiftBleBaseCentralManager.shared.disconnect()
    }

    /// 开始一个与设备通信的任务
    public func addTaskWithTaskID(_ operationID: MKAISwiftTaskOperationID,
                                  characteristic: CBCharacteristic?,
                                  commandData: String,
                                  successBlock: @escaping ([String: Any]) -> Void,
                                  failureBlock: @escaping (Error) -> Void) {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailed(MKAISwiftError.centralManager("The current connection device is in disconnect"), block: failureBlock)
            return
        }
        guard !commandData.isEmpty else {
            operationFailed(MKAISwiftError.centralManager("The data sent to the device cannot be empty"), block: failureBlock)
            return
        }
        guard let characteristic = characteristic else {
            operationFailed(MKAISwiftError.centralManager("Characteristic error"), block: failureBlock)
            return
        }
        let operation = MKAISwiftOperation(operationID: operationID, commandBlock: { [weak self] in
            guard let self = self else { return }
            self.saveToLogData(commandData, appToDevice: true)
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandData,
                                                                     characteristic: characteristic,
                                                                     type: .withResponse)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            if let error = error {
                self.operationFailed(error, block: failureBlock)
                return
            }
            guard let returnData = returnData as? [String: Any] else {
                self.operationFailed(MKAISwiftError.centralManager("Request data error"), block: failureBlock)
                return
            }
            self.taskSuccess(["msg": "success", "code": "1", "result": returnData], block: successBlock)
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 开始一个读取设备特征的任务
    public func addReadTaskWithTaskID(_ operationID: MKAISwiftTaskOperationID,
                                      characteristic: CBCharacteristic?,
                                      successBlock: @escaping ([String: Any]) -> Void,
                                      failureBlock: @escaping (Error) -> Void) {
        guard MKSwiftBleBaseCentralManager.shared.readyToCommunication else {
            operationFailed(MKAISwiftError.centralManager("The current connection device is in disconnect"), block: failureBlock)
            return
        }
        guard let characteristic = characteristic else {
            operationFailed(MKAISwiftError.centralManager("Characteristic error"), block: failureBlock)
            return
        }
        let operation = MKAISwiftOperation(operationID: operationID, commandBlock: {
            MKSwiftBleBaseCentralManager.shared.peripheral()?.readValue(for: characteristic)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            if let error = error {
                self.operationFailed(error, block: failureBlock)
                return
            }
            guard let returnData = returnData as? [String: Any] else {
                self.operationFailed(MKAISwiftError.centralManager("Request data error"), block: failureBlock)
                return
            }
            self.taskSuccess(["msg": "success", "code": "1", "result": returnData], block: successBlock)
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 将一个已经创建好的通信任务加入队列
    public func addOperation(_ operation: MKAISwiftOperation) {
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    /// 是否打开设备存储数据监听
    public func notifyStorageData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let storageDataCharacteristic = peripheral.mk_ai_storageData else {
            return false
        }
        peripheral.setNotifyValue(notify, for: storageDataCharacteristic)
        return true
    }

    /// 是否打开日志数据监听
    public func notifyLogData(_ notify: Bool) -> Bool {
        guard connectStatus == .connected,
              let peripheral = peripheral(),
              let logCharacteristic = peripheral.mk_ai_log else {
            return false
        }
        peripheral.setNotifyValue(notify, for: logCharacteristic)
        return true
    }

    // MARK: - 密码登录

    private func connectPeripheral(_ peripheral: CBPeripheral,
                                   sucBlock: @escaping (CBPeripheral) -> Void,
                                   failedBlock: @escaping (Error) -> Void) {
        self.sucBlock = nil
        self.sucBlock = sucBlock
        self.failedBlock = nil
        self.failedBlock = failedBlock
        let afPeripheral = MKAISwiftPeripheral(peripheral: peripheral)
        Task { [weak self] in
            guard let self = self else { return }
            do {
                let connectedPeripheral = try await MKSwiftBleBaseCentralManager.shared.connectDevice(afPeripheral)
                if !self.password.isEmpty && self.password.count == 8 {
                    // 需要密码登录
                    self.logToLocal("密码登录")
                    self.sendPasswordToDevice()
                    return
                }
                // 免密登录
                self.logToLocal("免密登录")
                self.dispatchMainSafe {
                    self.connectStatus = .connected
                    NotificationCenter.default.post(name: .mk_ai_peripheralConnectStateChangedNotification, object: nil)
                    self.sucBlock?(connectedPeripheral)
                }
            } catch {
                self.operationFailed(error, block: failedBlock)
            }
        }
    }

    private func sendPasswordToDevice() {
        var commandData = "ed01000108"
        for char in password {
            commandData += String(format: "%1lx", char.asciiValue ?? 0)
        }
        let operation = MKAISwiftOperation(operationID: .connectPassword, commandBlock: { [weak self] in
            guard let self = self else { return }
            self.saveToLogData(commandData, appToDevice: true)
            guard let passwordCharacteristic = MKSwiftBleBaseCentralManager.shared.peripheral()?.mk_ai_password else {
                return
            }
            MKSwiftBleBaseCentralManager.shared.sendDataToPeripheral(commandData,
                                                                     characteristic: passwordCharacteristic,
                                                                     type: .withResponse)
        }, completeBlock: { [weak self] error, returnData in
            guard let self = self else { return }
            let resultDic = returnData as? [String: Any]
            if error != nil || resultDic == nil || (resultDic?["state"] as? String) != "01" {
                // 密码错误
                self.operationFailed(MKAISwiftError.centralManager("Password Error"), block: self.failedBlock)
                return
            }
            // 密码正确
            self.dispatchMainSafe {
                self.connectStatus = .connected
                NotificationCenter.default.post(name: .mk_ai_peripheralConnectStateChangedNotification, object: nil)
                if let peripheral = MKSwiftBleBaseCentralManager.shared.peripheral() {
                    self.sucBlock?(peripheral)
                }
            }
        })
        MKSwiftBleBaseCentralManager.shared.addOperation(operation)
    }

    // MARK: - Private method

    private func taskSuccess(_ dic: [String: Any], block: @escaping ([String: Any]) -> Void) {
        dispatchMainSafe {
            block(dic)
        }
    }

    func operationFailed(_ error: Error, block: ((Error) -> Void)?) {
        guard let block = block else { return }
        dispatchMainSafe {
            block(error)
        }
    }

    func dispatchMainSafe(_ block: @escaping () -> Void) {
        if Thread.isMainThread {
            block()
        } else {
            DispatchQueue.main.async(execute: block)
        }
    }

    func saveToLogData(_ string: String, appToDevice: Bool) {
        guard !string.isEmpty else { return }
        let function = appToDevice ? "App To Device" : "Device To App"
        logToLocal("\(function)---->\(string)")
    }

    func logToLocal(_ string: String) {
        guard !string.isEmpty else { return }
        MKSwiftBleLogManager.saveData(fileName: logName, dataList: [string])
    }
}
