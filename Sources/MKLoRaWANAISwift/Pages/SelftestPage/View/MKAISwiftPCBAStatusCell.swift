//
//  MKAISwiftPCBAStatusCell.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKAISwiftPCBAStatusCellModel {

    public var value0: String = ""

    public var value1: String = ""

    public var value2: String = ""

    public init() {}
}

// MARK: - Cell
public class MKAISwiftPCBAStatusCell: MKSwiftBaseCell {

    public var dataModel: MKAISwiftPCBAStatusCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKAISwiftPCBAStatusCell {
        let identifier = "MKAISwiftPCBAStatusCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKAISwiftPCBAStatusCell {
            return cell
        }
        return MKAISwiftPCBAStatusCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        contentView.addSubview(valueLabel0)
        contentView.addSubview(valueLabel1)
        contentView.addSubview(valueLabel2)
    }

    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - super method

    public override func layoutSubviews() {
        super.layoutSubviews()

        msgLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(120)
            make.centerY.equalTo(contentView.snp.centerY)
            make.height.equalTo(msgLabel.font.lineHeight)
        }
        valueLabel0.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(valueLabel0.font.lineHeight)
        }
        valueLabel1.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel0.snp.right).offset(20)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(valueLabel1.font.lineHeight)
        }
        valueLabel2.snp.remakeConstraints { make in
            make.left.equalTo(valueLabel1.snp.right).offset(20)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(valueLabel2.font.lineHeight)
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        valueLabel0.text = MKValid.safeString(dataModel.value0)
        valueLabel1.text = MKValid.safeString(dataModel.value1)
        valueLabel2.text = MKValid.safeString(dataModel.value2)
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.text = "PCBA Status:"
        return msgLabel
    }()

    private lazy var valueLabel0: UILabel = {
        fetchValueLabel()
    }()

    private lazy var valueLabel1: UILabel = {
        fetchValueLabel()
    }()

    private lazy var valueLabel2: UILabel = {
        fetchValueLabel()
    }()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(13)
        return label
    }
}
