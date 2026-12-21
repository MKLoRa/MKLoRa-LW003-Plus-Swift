//
//  MKAISwiftBatteryInfoCell.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model

public class MKAISwiftBatteryInfoCellModel {

    public var msg: String = ""

    public var workTimes: String = ""

    public var advCount: String = ""

    public var scanTime: String = ""

    public var gpsFixTime: String = ""

    public var axisWakeupTimes: String = ""

    public var powerIndicateTotalTime: String = ""

    public var bleIndicateTotalTime: String = ""

    public var loraIndicateTotalTime: String = ""

    public var gpsIndicateTotalTime: String = ""

    public var wifiIndicateTotalTime: String = ""

    public var loraSendCount: String = ""

    public var loraPowerConsumption: String = ""

    public var batteryPower: String = ""

    public init() {}

    /// 对齐 OC `mk_modelSetWithJSON:`
    public func setValuesWithJSON(_ json: [String: Any]) {
        workTimes = MKValid.safeString(json["workTimes"])
        advCount = MKValid.safeString(json["advCount"])
        scanTime = MKValid.safeString(json["scanTime"])
        gpsFixTime = MKValid.safeString(json["gpsFixTime"])
        axisWakeupTimes = MKValid.safeString(json["axisWakeupTimes"])
        powerIndicateTotalTime = MKValid.safeString(json["powerIndicateTotalTime"])
        bleIndicateTotalTime = MKValid.safeString(json["bleIndicateTotalTime"])
        loraIndicateTotalTime = MKValid.safeString(json["loraIndicateTotalTime"])
        gpsIndicateTotalTime = MKValid.safeString(json["gpsIndicateTotalTime"])
        wifiIndicateTotalTime = MKValid.safeString(json["wifiIndicateTotalTime"])
        loraSendCount = MKValid.safeString(json["loraSendCount"])
        loraPowerConsumption = MKValid.safeString(json["loraPowerConsumption"])
        batteryPower = MKValid.safeString(json["batteryPower"])
    }
}

// MARK: - Cell

/// 电池电量消耗 Cell（对应 OC `MKAIBatteryInfoCell`）
public class MKAISwiftBatteryInfoCell: MKSwiftBaseCell {

    public var dataModel: MKAISwiftBatteryInfoCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> MKAISwiftBatteryInfoCell {
        let identifier = "MKAISwiftBatteryInfoCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKAISwiftBatteryInfoCell {

            return cell

        }

        return MKAISwiftBatteryInfoCell(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Initialization

    public override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(workTimeLabel)
        contentView.addSubview(advCountLabel)
        contentView.addSubview(scanTimeLabel)
        contentView.addSubview(gpsFixTimeLabel)
        contentView.addSubview(axisWakeupTimesLabel)
        contentView.addSubview(powerIndicateTotalTimeLabel)
        contentView.addSubview(bleIndicateTotalTimeLabel)
        contentView.addSubview(loraIndicateTotalTimeLabel)
        contentView.addSubview(gpsIndicateTotalTimeLabel)
        contentView.addSubview(wifiIndicateTotalTimeLabel)
        contentView.addSubview(loraPowerLabel)
        contentView.addSubview(loraSendCountLabel)
        contentView.addSubview(batteryPowerLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Layout

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalToSuperview().offset(10)
            make.height.equalTo(MKFont.font(15).lineHeight)
        }

        workTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.msgLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        advCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.workTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        scanTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.advCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        gpsFixTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.scanTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        axisWakeupTimesLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.gpsFixTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        powerIndicateTotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.axisWakeupTimesLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        bleIndicateTotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.powerIndicateTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraIndicateTotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.bleIndicateTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        gpsIndicateTotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraIndicateTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        wifiIndicateTotalTimeLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.gpsIndicateTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraSendCountLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.wifiIndicateTotalTimeLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        loraPowerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraSendCountLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }

        batteryPowerLabel.snp.remakeConstraints { make in
            make.left.equalToSuperview().offset(15)
            make.right.equalToSuperview().offset(-15)
            make.top.equalTo(self.loraPowerLabel.snp.bottom).offset(10)
            make.height.equalTo(MKFont.font(13).lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }

        msgLabel.text = MKValid.safeString(dataModel.msg)
        workTimeLabel.text = MKValid.safeString(dataModel.workTimes) + " s"
        advCountLabel.text = MKValid.safeString(dataModel.advCount) + " times"
        scanTimeLabel.text = MKValid.safeString(dataModel.scanTime) + "s"
        gpsFixTimeLabel.text = MKValid.safeString(dataModel.gpsFixTime) + "s"
        axisWakeupTimesLabel.text = MKValid.safeString(dataModel.axisWakeupTimes) + "s"
        powerIndicateTotalTimeLabel.text = MKValid.safeString(dataModel.powerIndicateTotalTime) + "s"
        bleIndicateTotalTimeLabel.text = MKValid.safeString(dataModel.bleIndicateTotalTime) + "s"
        loraIndicateTotalTimeLabel.text = MKValid.safeString(dataModel.loraIndicateTotalTime) + "s"
        gpsIndicateTotalTimeLabel.text = MKValid.safeString(dataModel.gpsIndicateTotalTime) + "s"
        wifiIndicateTotalTimeLabel.text = MKValid.safeString(dataModel.wifiIndicateTotalTime) + "s"
        loraPowerLabel.text = MKValid.safeString(dataModel.loraPowerConsumption) + " mAS"
        loraSendCountLabel.text = MKValid.safeString(dataModel.loraSendCount) + " times"
        batteryPowerLabel.text = String(format: "%.3f %@",
                                        Double(Int(dataModel.batteryPower) ?? 0) * 0.001,
                                        "mAH")

        setNeedsLayout()
    }

    // MARK: - UI Components

    private lazy var msgLabel: UILabel = {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(15)
        return label
    }()

    private lazy var workTimeLabel = fetchValueLabel()

    private lazy var advCountLabel = fetchValueLabel()

    private lazy var scanTimeLabel = fetchValueLabel()

    private lazy var gpsFixTimeLabel = fetchValueLabel()

    private lazy var axisWakeupTimesLabel = fetchValueLabel()

    private lazy var powerIndicateTotalTimeLabel = fetchValueLabel()

    private lazy var bleIndicateTotalTimeLabel = fetchValueLabel()

    private lazy var loraIndicateTotalTimeLabel = fetchValueLabel()

    private lazy var gpsIndicateTotalTimeLabel = fetchValueLabel()

    private lazy var wifiIndicateTotalTimeLabel = fetchValueLabel()

    private lazy var loraSendCountLabel = fetchValueLabel()

    private lazy var loraPowerLabel = fetchValueLabel()

    private lazy var batteryPowerLabel = fetchValueLabel()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .left
        label.font = MKFont.font(13)
        return label
    }
}
