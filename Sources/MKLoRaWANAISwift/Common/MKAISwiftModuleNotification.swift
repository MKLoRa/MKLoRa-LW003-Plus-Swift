//
//  MKAISwiftModuleNotification.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/18.
//

import Foundation

/// AE 模块内部使用的通知名（SDK 层的通知名见 `MKAISwiftDefines.swift`）
public extension Notification.Name {

    /// 返回扫描页面
    static let mk_ai_popToRootViewControllerNotification =
        Notification.Name("mk_ai_popToRootViewControllerNotification")

    /// DFU 升级完成后中央管理器被销毁
    static let mk_ai_centralDeallocNotification =
        Notification.Name("mk_ai_centralDeallocNotification")

    /// 进入 Debugger 模式
    static let mk_ai_startDebuggerMode = Notification.Name("mk_ai_startDebuggerMode")

    /// 退出 Debugger 模式
    static let mk_ai_stopDebuggerMode = Notification.Name("mk_ai_stopDebuggerMode")

    /// 需要关闭当前弹窗
    static let mk_ai_needDismissAlert = Notification.Name("mk_ai_needDismissAlert")

    /// DFU 升级开始
    static let mk_ai_startDfuProcessNotification =
        Notification.Name("mk_ai_startDfuProcessNotification")
}
