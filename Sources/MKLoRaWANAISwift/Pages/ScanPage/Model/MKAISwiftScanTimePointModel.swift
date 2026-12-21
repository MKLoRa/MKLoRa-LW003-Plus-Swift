//
//  MKAISwiftScanTimePointModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import Foundation

import MKLoRaSwiftCommonModule

/// 扫描时间点模型（对应 OC `MKAIScanTimePointModel`）
public class MKAISwiftScanTimePointModel: MKAISwiftScanTimePointProtocol {

    /// 0~23
    public var hour: Int = 0

    /// 0~5，依次对应00/10/20/30/40/50分
    public var minuteGear: Int = 0

    public init() {}

    /// 由公共库时间点模型转换
    public convenience init(model: MKLoRaSwiftScanTimePointModel) {
        self.init()
        hour = model.hour
        minuteGear = model.minuteGear
    }
}
