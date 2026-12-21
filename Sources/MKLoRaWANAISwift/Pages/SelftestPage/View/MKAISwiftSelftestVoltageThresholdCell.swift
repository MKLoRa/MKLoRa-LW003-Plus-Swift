//
//  MKAISwiftSelftestVoltageThresholdCell.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKAISwiftSelftestVoltageThresholdCellModel {

    /// 当前cell所在的index
    public var index: Int = 0

    /// 左侧显示的msg
    public var msg: String = ""

    /// 0~20
    public var threshold: Int = 0

    public init() {}
}

// MARK: - Delegate
public protocol MKAISwiftSelftestVoltageThresholdCellDelegate: AnyObject {

    func ai_selftestVoltageThresholdCellThresholdChanged(_ index: Int, threshold: Int)
}

// MARK: - Cell
public class MKAISwiftSelftestVoltageThresholdCell: MKSwiftBaseCell {

    public var dataModel: MKAISwiftSelftestVoltageThresholdCellModel? {
        didSet {
            updateContent()
        }
    }

    public weak var delegate: MKAISwiftSelftestVoltageThresholdCellDelegate?

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKAISwiftSelftestVoltageThresholdCell {
        let identifier = "MKAISwiftSelftestVoltageThresholdCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKAISwiftSelftestVoltageThresholdCell {
            return cell
        }
        return MKAISwiftSelftestVoltageThresholdCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(selectedButton)
        contentView.addSubview(unitLabel)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(selectedButton.snp.left).offset(-10)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        unitLabel.snp.remakeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(15)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(unitLabel.font.lineHeight)
        }
        selectedButton.snp.remakeConstraints { make in
            make.right.equalTo(unitLabel.snp.left).offset(-5)
            make.width.equalTo(50)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(30)
        }
    }

    // MARK: - event method

    @objc private func selectedButtonPressed() {
        //隐藏其他cell里面的输入框键盘
        NotificationCenter.default.post(name: Notification.Name("MKTextFieldNeedHiddenKeyboard"), object: nil)
        let currentTitle = selectedButton.titleLabel?.text ?? ""
        let row = thresholdList.firstIndex(of: currentTitle) ?? 0
        let pickView = MKSwiftPickerView()
        pickView.showPickView(with: thresholdList, selectedRow: row) { [weak self] currentRow in
            guard let self = self else { return }
            self.selectedButton.setTitle(self.thresholdList[currentRow], for: .normal)
            self.delegate?.ai_selftestVoltageThresholdCellThresholdChanged(self.dataModel?.index ?? 0,
                                                                          threshold: currentRow)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel, dataModel.threshold <= 20 else { return }
        msgLabel.text = MKValid.safeString(dataModel.msg)
        selectedButton.setTitle(thresholdList[dataModel.threshold], for: .normal)
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        return msgLabel
    }()

    private lazy var unitLabel: UILabel = {
        let unitLabel = UILabel()
        unitLabel.textColor = MKColor.defaultText
        unitLabel.font = MKFont.font(13)
        unitLabel.textAlignment = .left
        unitLabel.text = "V"
        return unitLabel
    }()

    private lazy var selectedButton: UIButton = {
        let selectedButton = UIButton(type: .custom)
        selectedButton.setTitleColor(.white, for: .normal)
        selectedButton.backgroundColor = MKColor.navBar
        selectedButton.layer.masksToBounds = true
        selectedButton.layer.cornerRadius = 6
        selectedButton.addTarget(self, action: #selector(selectedButtonPressed), for: .touchUpInside)
        selectedButton.titleLabel?.font = MKFont.font(13)
        return selectedButton
    }()

    private lazy var thresholdList: [String] = {
        ["2.2", "2.25", "2.3", "2.35", "2.4",
         "2.45", "2.5", "2.55", "2.6", "2.65",
         "2.7", "2.75", "2.8", "2.85", "2.9",
         "2.95", "3.0", "3.05", "3.1", "3.15",
         "3.2"]
    }()
}
