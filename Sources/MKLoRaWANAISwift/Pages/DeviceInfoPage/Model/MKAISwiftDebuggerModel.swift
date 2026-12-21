//
//  MKAISwiftDebuggerModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKLoRaSwiftCommonModule

/// Debugger 页面数据模型（对应 OC `MKAIDebuggerModel`）
public class MKAISwiftDebuggerModel: NSObject, MKLoRaSwiftDebuggerPageProtocol {

    /// 设备mac地址，由控制器赋值
    public var macAddress: String = ""

    private var logBlock: ((String) -> Void)?

    private let databaseName = "MKAILogDB"

    private let tableName = "MKAILogDataTable"

    // MARK: - MKLoRaSwiftDebuggerPageProtocol

    public func fetchLogData(sucBlock: @escaping ([[String: Any]]) -> Void,
                             failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.readLocalLogs(macAddress: macAddress,
                                                    databaseName: databaseName,
                                                    tableName: tableName,
                                                    sucBlock: { logList in
                                                        sucBlock(logList.map { $0 as [String: Any] })
                                                    },
                                                    failedBlock: failedBlock)
    }

    public func deleteAllLogs(sucBlock: @escaping () -> Void,
                              failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.deleteDatas(macAddress: macAddress,
                                                  databaseName: databaseName,
                                                  tableName: tableName,
                                                  sucBlock: sucBlock,
                                                  failedBlock: failedBlock)
    }

    public func insertLogDatas(_ logList: [[String: Any]],
                               macAddress: String,
                               sucBlock: @escaping () -> Void,
                               failedBlock: @escaping (NSError) -> Void) {
        MKLoRaSwiftLogDatabaseManager.insertLogDatas(logList,
                                                     macAddress: macAddress,
                                                     databaseName: databaseName,
                                                     tableName: tableName,
                                                     sucBlock: sucBlock,
                                                     failedBlock: failedBlock)
    }

    public func startDebuggerMode(logBlock: @escaping (String) -> Void) {
        self.logBlock = logBlock
        MKAISwiftCentralManager.shared.logDelegate = self
        _ = MKAISwiftCentralManager.shared.notifyLogData(true)
    }

    public func stopDebuggerMode() {
        logBlock = nil
        _ = MKAISwiftCentralManager.shared.notifyLogData(false)
    }

    public var isDeviceConnected: Bool {
        MKAISwiftCentralManager.shared.connectStatus == .connected
    }

    // MARK: - MKLoRaSwiftDebuggerPageProtocol optional

    public func debuggerModeStartNotificationName() -> String? {
        "mk_ai_startDebuggerMode"
    }

    public func debuggerModeStopNotificationName() -> String? {
        "mk_ai_stopDebuggerMode"
    }

    public func popToRootViewControllerNotificationName() -> String? {
        "mk_ai_popToRootViewControllerNotification"
    }

    public func peripheralConnectStateChangedNotificationName() -> String? {
        "mk_ai_peripheralConnectStateChangedNotification"
    }
}

// MARK: - MKAISwiftCentralManagerLogDelegate
extension MKAISwiftDebuggerModel: MKAISwiftCentralManagerLogDelegate {

    public func mk_ai_receiveLog(_ deviceLog: String) {
        guard let logBlock = logBlock, !deviceLog.isEmpty else { return }
        logBlock(deviceLog)
    }
}
