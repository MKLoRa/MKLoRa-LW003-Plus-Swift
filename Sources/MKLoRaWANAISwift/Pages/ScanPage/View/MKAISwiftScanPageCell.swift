//
//  MKAISwiftScanPageCell.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Delegate

public protocol MKAISwiftScanPageCellDelegate: AnyObject {

    /// 连接按钮点击事件
    /// - Parameter index: 当前 cell 的 row
    func ai_scanCellConnectButtonPressed(_ index: Int)
}

// MARK: - Cell

/// 扫描页面设备 cell（对应 OC `MKAIScanPageCell`）
public class MKAISwiftScanPageCell: MKSwiftBaseCell {

    private let offset_X: CGFloat = 15
    private let rssiIconWidth: CGFloat = 20
    private let rssiIconHeight: CGFloat = 14
    private let connectButtonWidth: CGFloat = 80
    private let connectButtonHeight: CGFloat = 30
    private let batteryIconWidth: CGFloat = 22
    private let batteryIconHeight: CGFloat = 12

    public var dataModel: MKAISwiftScanPageModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKAISwiftScanPageCellDelegate?

    // MARK: - Class Methods

    public class func initCellWithTableView(_ tableView: UITableView) -> Self {
        let identifier = "MKAISwiftScanPageCellIdenty"

        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? Self {

            return cell

        }

        return Self(style: .default, reuseIdentifier: identifier)
    }

    // MARK: - Lifecycle

    public required override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(rssiIcon)
        contentView.addSubview(rssiLabel)
        contentView.addSubview(deviceNameLabel)
        contentView.addSubview(macLabel)
        contentView.addSubview(connectButton)
        contentView.addSubview(tempIcon)
        contentView.addSubview(tempLabel)
        contentView.addSubview(humidityIcon)
        contentView.addSubview(humidityLabel)
        contentView.addSubview(timeLabel)
        contentView.addSubview(batteryIcon)
        contentView.addSubview(batteryLabel)
        contentView.addSubview(bottomLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    public override func layoutSubviews() {
        super.layoutSubviews()

        rssiIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.top.equalTo(10)
            make.width.equalTo(rssiIconWidth)
            make.height.equalTo(rssiIconHeight)
        }
        rssiLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(rssiIcon)
            make.width.equalTo(40)
            make.top.equalTo(rssiIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        connectButton.snp.remakeConstraints { make in
            make.right.equalTo(-offset_X)
            make.width.equalTo(connectButtonWidth)
            make.top.equalTo(5)
            make.height.equalTo(connectButtonHeight)
        }
        let nameWidth = (MKScreen.width - 2 * offset_X - rssiIconWidth - 10 - 8 - connectButtonWidth)
        let nameSize = String.size(with: deviceNameLabel.text ?? "",
                                   font: deviceNameLabel.font,
                                   maxSize: CGSize(width: nameWidth, height: CGFloat.greatestFiniteMagnitude))
        deviceNameLabel.snp.remakeConstraints { make in
            make.left.equalTo(rssiIcon.snp.right).offset(15)
            make.centerY.equalTo(rssiIcon)
            make.right.equalTo(connectButton.snp.left).offset(-8)
            make.height.equalTo(nameSize.height)
        }
        macLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(connectButton.snp.left).offset(-5)
            make.top.equalTo(deviceNameLabel.snp.bottom).offset(3)
            make.height.equalTo(MKFont.font(12).lineHeight)
        }
        batteryIcon.snp.remakeConstraints { make in
            make.left.equalTo(20)
            make.width.equalTo(batteryIconWidth)
            make.top.equalTo(macLabel.snp.bottom).offset(15)
            make.height.equalTo(batteryIconHeight)
        }
        batteryLabel.snp.remakeConstraints { make in
            make.centerX.equalTo(batteryIcon)
            make.width.equalTo(50)
            make.top.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        tempIcon.snp.remakeConstraints { make in
            make.left.equalTo(batteryIcon.snp.right).offset(5)
            make.width.equalTo(20)
            make.centerY.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(20)
        }
        tempLabel.snp.remakeConstraints { make in
            make.left.equalTo(tempIcon.snp.right).offset(5)
            make.width.equalTo(60)
            make.centerY.equalTo(tempIcon)
            make.height.equalTo(30)
        }
        humidityIcon.snp.remakeConstraints { make in
            make.left.equalTo(tempLabel.snp.right).offset(5)
            make.width.equalTo(20)
            make.centerY.equalTo(batteryIcon.snp.bottom).offset(2)
            make.height.equalTo(20)
        }
        humidityLabel.snp.remakeConstraints { make in
            make.left.equalTo(humidityIcon.snp.right).offset(5)
            make.width.equalTo(60)
            make.centerY.equalTo(tempIcon)
            make.height.equalTo(30)
        }
        timeLabel.snp.remakeConstraints { make in
            make.left.equalTo(connectButton)
            make.right.equalTo(-15)
            make.centerY.equalTo(tempIcon)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
        bottomLabel.snp.remakeConstraints { make in
            make.left.equalTo(deviceNameLabel)
            make.right.equalTo(-15)
            make.top.equalTo(tempIcon.snp.bottom).offset(5)
            make.height.equalTo(MKFont.font(10).lineHeight)
        }
    }

    // MARK: - event method

    @objc private func connectButtonPressed() {
        delegate?.ai_scanCellConnectButtonPressed(dataModel?.index ?? 0)
    }

    // MARK: - setter

    private func updateContent() {
        guard let dataModel = dataModel else {
            return
        }
        // 顶部
        rssiLabel.text = "\(dataModel.rssi)dBm"
        deviceNameLabel.text = (MKValid.isStringValid(dataModel.deviceName) ? dataModel.deviceName : "N/A")
        macLabel.text = "MAC: " + (MKValid.isStringValid(dataModel.macAddress) ? dataModel.macAddress : "N/A")
        timeLabel.text = dataModel.scanTime
        connectButton.isHidden = !dataModel.connectable
        if dataModel.lowPower {
            // 低电
            batteryIcon.image = MKAISwiftResource.icon(name: "ai_scan_lowBatteryIcon")
        } else {
            batteryIcon.image = MKAISwiftResource.icon(name: "ai_scan_batteryIcon")
        }
        if dataModel.deviceType == "00" {
            if dataModel.lowPower {
                batteryLabel.text = "Low"
            } else {
                batteryLabel.text = "Full"
            }
        } else {
            batteryLabel.text = dataModel.battery + "%"
        }
        if dataModel.temperature == "ffff" {
            // 数据无效
            tempIcon.isHidden = true
            tempLabel.text = ""
        } else {
            tempIcon.isHidden = false
            tempLabel.text = dataModel.temperature + " °C"
        }
        if dataModel.humidity == "ffff" {
            // 数据无效
            humidityIcon.isHidden = true
            humidityLabel.text = ""
        } else {
            humidityIcon.isHidden = false
            humidityLabel.text = dataModel.humidity + " %RH"
        }
        let txPower = (dataModel.txPower != nil ? "\(dataModel.txPower ?? 0)dBm" : "N/A")
        bottomLabel.text = "Tx Power: " + txPower + "     " + dataModel.voltage + "V"
    }

    // MARK: - getter

    private lazy var rssiIcon: UIImageView = {
        let rssiIcon = UIImageView()
        rssiIcon.image = MKAISwiftResource.icon(name: "ai_scan_rssiIcon")
        return rssiIcon
    }()

    private lazy var rssiLabel: UILabel = {
        let rssiLabel = UILabel()
        rssiLabel.textColor = MKColor.rgb(102, 102, 102)
        rssiLabel.textAlignment = .center
        rssiLabel.font = MKFont.font(10)
        return rssiLabel
    }()

    private lazy var deviceNameLabel: UILabel = {
        let deviceNameLabel = UILabel()
        deviceNameLabel.textAlignment = .left
        deviceNameLabel.font = MKFont.font(15)
        deviceNameLabel.textColor = MKColor.defaultText
        return deviceNameLabel
    }()

    private lazy var macLabel: UILabel = createLabel(with: MKFont.font(12))

    private lazy var connectButton: UIButton = {
        let connectButton = UIButton(type: .custom)
        connectButton.backgroundColor = MKColor.navBar
        connectButton.setTitle("CONNECT", for: .normal)
        connectButton.setTitleColor(.white, for: .normal)
        connectButton.titleLabel?.font = MKFont.font(15)
        connectButton.layer.masksToBounds = true
        connectButton.layer.cornerRadius = 10
        connectButton.addTarget(self, action: #selector(connectButtonPressed), for: .touchUpInside)
        return connectButton
    }()

    private lazy var timeLabel: UILabel = {
        let timeLabel = UILabel()
        timeLabel.textColor = MKColor.defaultText
        timeLabel.textAlignment = .left
        timeLabel.font = MKFont.font(10)
        timeLabel.text = "N/A"
        return timeLabel
    }()

    private lazy var tempIcon: UIImageView = {
        let tempIcon = UIImageView()
        tempIcon.image = MKAISwiftResource.icon(name: "ai_scan_temperature")
        return tempIcon
    }()

    private lazy var tempLabel: UILabel = createLabel(with: MKFont.font(10))

    private lazy var humidityIcon: UIImageView = {
        let humidityIcon = UIImageView()
        humidityIcon.image = MKAISwiftResource.icon(name: "ai_scan_humidity")
        return humidityIcon
    }()

    private lazy var humidityLabel: UILabel = createLabel(with: MKFont.font(10))

    private lazy var batteryIcon: UIImageView = {
        let batteryIcon = UIImageView()
        batteryIcon.image = MKAISwiftResource.icon(name: "ai_scan_batteryIcon")
        return batteryIcon
    }()

    private lazy var batteryLabel: UILabel = {
        let batteryLabel = createLabel(with: MKFont.font(10))
        batteryLabel.textAlignment = .center
        return batteryLabel
    }()

    private lazy var bottomLabel: UILabel = {
        let bottomLabel = createLabel(with: MKFont.font(10))
        bottomLabel.textAlignment = .left
        return bottomLabel
    }()

    private func createLabel(with font: UIFont) -> UILabel {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.rgb(102, 102, 102)
        msgLabel.textAlignment = .left
        msgLabel.font = font
        return msgLabel
    }
}
