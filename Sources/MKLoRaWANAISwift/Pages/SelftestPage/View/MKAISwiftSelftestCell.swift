//
//  MKAISwiftSelftestCell.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

// MARK: - Model
public class MKAISwiftSelftestCellModel {

    public var value0: String = ""

    public var value1: String = ""

    public var value2: String = ""

    public var value3: String = ""

    public var value4: String = ""

    public var value5: String = ""

    public var value6: String = ""

    public var value7: String = ""

    public init() {}
}

// MARK: - Cell
public class MKAISwiftSelftestCell: MKSwiftBaseCell {

    public var dataModel: MKAISwiftSelftestCellModel? {
        didSet {
            updateContent()
        }
    }

    // MARK: - Class method

    public class func initCellWithTableView(_ tableView: UITableView) -> MKAISwiftSelftestCell {
        let identifier = "MKAISwiftSelftestCellIdenty"
        if let cell = tableView.dequeueReusableCell(withIdentifier: identifier) as? MKAISwiftSelftestCell {
            return cell
        }
        return MKAISwiftSelftestCell(style: .default, reuseIdentifier: identifier)
    }

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        contentView.addSubview(msgLabel)
        for label in valueLabels {
            contentView.addSubview(label)
        }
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
            make.top.equalTo(10)
            make.height.equalTo(msgLabel.font.lineHeight)
        }

        let labelWidth = (contentView.frame.size.width - 8 * 15) / 7
        guard let firstLabel = valueLabels.first, valueLabels.count == 8 else { return }

        firstLabel.snp.remakeConstraints { make in
            make.left.equalTo(msgLabel.snp.right).offset(5)
            make.width.equalTo(30)
            make.centerY.equalTo(msgLabel.snp.centerY)
            make.height.equalTo(firstLabel.font.lineHeight)
        }

        let secondLabel = valueLabels[1]
        secondLabel.snp.remakeConstraints { make in
            make.left.equalTo(15)
            make.width.equalTo(labelWidth)
            make.top.equalTo(msgLabel.snp.bottom).offset(10)
            make.height.equalTo(secondLabel.font.lineHeight)
        }

        for index in 2 ..< valueLabels.count {
            let label = valueLabels[index]
            let preLabel = valueLabels[index - 1]
            label.snp.remakeConstraints { make in
                make.left.equalTo(preLabel.snp.right).offset(15)
                make.width.equalTo(labelWidth)
                make.centerY.equalTo(secondLabel.snp.centerY)
                make.height.equalTo(label.font.lineHeight)
            }
        }
    }

    // MARK: - Private method

    private func updateContent() {
        guard let dataModel = dataModel else { return }
        let values = [dataModel.value0, dataModel.value1, dataModel.value2, dataModel.value3,
                      dataModel.value4, dataModel.value5, dataModel.value6, dataModel.value7]
        for (index, label) in valueLabels.enumerated() where index < values.count {
            label.text = MKValid.safeString(values[index])
        }
        setNeedsLayout()
    }

    // MARK: - getter

    private lazy var msgLabel: UILabel = {
        let msgLabel = UILabel()
        msgLabel.textColor = MKColor.defaultText
        msgLabel.textAlignment = .left
        msgLabel.font = MKFont.font(15)
        msgLabel.text = "Selftest Status:"
        return msgLabel
    }()

    private lazy var valueLabels: [UILabel] = {
        var labels: [UILabel] = []
        for _ in 0 ..< 8 {
            labels.append(fetchValueLabel())
        }
        return labels
    }()

    private func fetchValueLabel() -> UILabel {
        let label = UILabel()
        label.textColor = MKColor.defaultText
        label.textAlignment = .center
        label.font = MKFont.font(13)
        return label
    }
}
