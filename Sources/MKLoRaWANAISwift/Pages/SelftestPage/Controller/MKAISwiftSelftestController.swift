//
//  MKAISwiftSelftestController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKAISwiftSelftestController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKAISwiftSelftestCellModel] = []

    private var section1List: [MKAISwiftPCBAStatusCellModel] = []

    private var section2List: [MKAISwiftSelftestVoltageThresholdCellModel] = []

    private var section3List: [MKSwiftTextFieldCellModel] = []

    private var section4List: [MKAISwiftSelftestVoltageThresholdCellModel] = []

    private var section5List: [MKSwiftTextFieldCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel = MKAISwiftSelftestModel()

    deinit {
        print("MKAISwiftSelftestController销毁")
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        MKLoRaSwiftKeyboardManager.registerDodgeView(view, shiftHeight: 50)
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.loadSectionDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func saveDataToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Config...", in: view, isPenetration: false)
        dataModel.configData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - loadSections

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()

        for _ in 0 ..< 6 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKAISwiftSelftestCellModel()
        if (Int(dataModel.thData) ?? 0) == 0 && (Int(dataModel.flash) ?? 0) == 0 {
            cellModel.value0 = "0"
        }
        cellModel.value1 = ((Int(dataModel.flash) ?? 0) == 1 ? "1" : "")
        cellModel.value2 = ((Int(dataModel.thData) ?? 0) == 1 ? "2" : "")
        cellModel.value3 = ((Int(dataModel.axis) ?? 0) == 1 ? "3" : "")
        cellModel.value4 = ((Int(dataModel.gps) ?? 0) == 1 ? "4" : "")

        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKAISwiftPCBAStatusCellModel()
        cellModel.value0 = ((Int(dataModel.pcbaStatus) ?? 0) == 0 ? "0" : "")
        cellModel.value1 = ((Int(dataModel.pcbaStatus) ?? 0) == 1 ? "1" : "")
        cellModel.value2 = ((Int(dataModel.pcbaStatus) ?? 0) == 2 ? "2" : "")
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKAISwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 0
        cellModel.msg = "Condition 1 Voltage Threshold"
        cellModel.threshold = dataModel.voltageThreshold1
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.sampleInterval1
        section3List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.sampleTimes1
        section3List.append(cellModel2)
    }

    private func loadSection4Datas() {
        let cellModel = MKAISwiftSelftestVoltageThresholdCellModel()
        cellModel.index = 1
        cellModel.msg = "Condition 2 Voltage Threshold"
        cellModel.threshold = dataModel.voltageThreshold2
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel1 = MKSwiftTextFieldCellModel()
        cellModel1.index = 2
        cellModel1.msg = "Min. Sample Interval"
        cellModel1.textPlaceholder = "1~1440"
        cellModel1.textFieldType = .realNumberOnly
        cellModel1.maxLength = 4
        cellModel1.unit = "Mins"
        cellModel1.textFieldValue = dataModel.sampleInterval2
        section5List.append(cellModel1)

        let cellModel2 = MKSwiftTextFieldCellModel()
        cellModel2.index = 3
        cellModel2.msg = "Sample Times"
        cellModel2.textPlaceholder = "1~100"
        cellModel2.textFieldType = .realNumberOnly
        cellModel2.maxLength = 3
        cellModel2.unit = "Times"
        cellModel2.textFieldValue = dataModel.sampleTimes2
        section5List.append(cellModel2)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Selftest Interface"
        rightButton.setImage(MKAISwiftResource.icon(name: "ai_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKAISwiftSelftestController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 {
            return 60
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftSelftestController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return section0List.count
        }
        if section == 1 {
            return section1List.count
        }
        if section == 2 {
            return section2List.count
        }
        if section == 3 {
            return section3List.count
        }
        if section == 4 {
            return section4List.count
        }
        if section == 5 {
            return section5List.count
        }

        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKAISwiftSelftestCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKAISwiftPCBAStatusCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKAISwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKAISwiftSelftestVoltageThresholdCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
        cell.dataModel = section5List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前cell所在的index
///   - textValue: 当前textField的值
extension MKAISwiftSelftestController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            //Condition 1 Voltage Threshold
            //Low-Power Min. Sample Interval
            dataModel.sampleInterval1 = textValue
            let cellModel = section3List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 1 {
            //Condition 1 Voltage Threshold
            //Low-Power Sample Times
            dataModel.sampleTimes1 = textValue
            let cellModel = section3List[1]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 2 {
            //Condition 2 Voltage Threshold
            //Low-Power Min. Sample Interval
            dataModel.sampleInterval2 = textValue
            let cellModel = section5List[0]
            cellModel.textFieldValue = textValue
            return
        }
        if index == 3 {
            //Condition 2 Voltage Threshold
            //Low-Power Sample Times
            dataModel.sampleTimes2 = textValue
            let cellModel = section5List[1]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKAISwiftSelftestVoltageThresholdCellDelegate
extension MKAISwiftSelftestController: MKAISwiftSelftestVoltageThresholdCellDelegate {

    public func ai_selftestVoltageThresholdCellThresholdChanged(_ index: Int, threshold: Int) {
        if index == 0 {
            //Condition 1 Voltage Threshold
            //Low-Power Voltage Threshold
            dataModel.voltageThreshold1 = threshold
            let cellModel = section2List[0]
            cellModel.threshold = threshold
            return
        }
        if index == 1 {
            //Condition 2 Voltage Threshold
            //Low-Power Voltage Threshold
            dataModel.voltageThreshold2 = threshold
            let cellModel = section4List[0]
            cellModel.threshold = threshold
            return
        }
    }
}
