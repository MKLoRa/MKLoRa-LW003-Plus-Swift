//
//  MKAISwiftTaskAdopterKey.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/21.
//

import Foundation

/// 任务解析字典的 key（对应 OC `mk_ai_totalNumKey` / `mk_ai_totalIndexKey` / `mk_ai_contentKey`）
public enum MKAISwiftTaskAdopterKey {

    /// 分包数据总包数
    public static let totalNum = "mk_ai_totalNumKey"

    /// 分包数据当前包序号
    public static let totalIndex = "mk_ai_totalIndexKey"

    /// 分包数据内容
    public static let content = "mk_ai_contentKey"
}
