//
//  MKAISwiftInterface.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation
@preconcurrency import CoreBluetooth

/// SDK 对外接口（对应 OC `MKAIInterface`）
///
/// OC `MKAIInterface.h/.m` 中只有读取/通用类接口，因此：
/// - 读接口（179 个，设备信息、系统参数、电池、蓝牙参数、模式参数、扫描过滤、
///   LoRaWAN、辅助功能、扫描参数、定位参数）：全部在 `MKAISwiftInterface+Read.swift`
/// - 配置写入接口（对应 OC `MKAIInterface+MKAIConfig`）：`MKAISwiftInterface+Config.swift`
///
/// 读接口调用方式：
/// `MKAISwiftInterface.ai_readXxx(sucBlock:failedBlock:)`
///
/// 写接口调用方式：
/// `MKAISwiftInterface.ai_configXxx(...sucBlock:failedBlock:)`
///
/// 成功回调返回 `[String: Any]`（`msg` / `code` / `result`），其中 `result` 为解析后的数据字典，
/// 具体字段见各方法注释（与 OC 头文件保持一致）。
public class MKAISwiftInterface {

    private init() {}
}
