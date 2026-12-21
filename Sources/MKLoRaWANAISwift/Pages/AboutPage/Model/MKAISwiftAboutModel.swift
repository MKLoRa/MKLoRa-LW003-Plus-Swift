//
//  MKAISwiftAboutModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// About 页面数据模型（对应 OC `MKAIAboutModel`）
public class MKAISwiftAboutModel: MKLoRaSwiftAboutPageProtocol {

    public var appName = ""

    public var appVersionLabel = ""

    public var firmwareLabel = ""

    public init() {
        appName = "LW003 Plus"
        // 与 OC 一致：AI 的 App 版本号写死在模型里
        appVersionLabel = "APP Version:1.0.0"
        firmwareLabel = "FW Version:1.0"
    }

    public var aboutIcon: UIImage? {
        MKAISwiftResource.icon(name: "ai_aboutIcon")
    }

    public var bottomIcon: UIImage? {
        MKAISwiftResource.icon(name: "ai_aboutBottomIcon")
    }
}
