//
//  MKAISwiftModuleRouter.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKLoRaSwiftCommonModule

/// 模块页面路由（替代 OC CTMediator 的 `Target_LoRaWANAI_Module`）
///
/// OC 通过 `Action_LoRaWANAI_Module_ScanController:` / `Action_LoRaWANAI_Module_AboutController:`
/// 对外提供页面，Swift 直接用静态方法返回控制器，宿主自行决定 push 还是 present。
@MainActor
public enum MKAISwiftModuleRouter {

    /// 扫描页面
    public static func scanController() -> UIViewController {
        MKAISwiftScanController()
    }

    /// 关于页面
    public static func aboutController() -> UIViewController {
        let vc = MKLoRaSwiftAboutController()
        vc.pageProtocol = MKAISwiftAboutModel()
        return vc
    }
}
