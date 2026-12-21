//
//  MKAISwiftBleGatewayController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// 蓝牙网关设置页（对应 OC `MKAIBleGatewayController`）
public class MKAISwiftBleGatewayController: MKSwiftBaseViewController {

    private lazy var dataModel: MKAISwiftBleGatewaySettingsModel = MKAISwiftBleGatewaySettingsModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftSettingTextCellModel] = []

    private var section1List: [MKSwiftSettingTextCellModel] = []

    private var section2List: [MKSwiftSettingTextCellModel] = []

    private var section3List: [MKSwiftSettingTextCellModel] = []

    private var section4List: [MKSwiftTextSwitchCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftTextButtonCellModel] = []

    private var section7List: [MKSwiftTextButtonCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        readDataFromDevice()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        MKLoRaSwiftKeyboardManager.registerDodgeView(view, shiftHeight: 50)
        loadSubViews()
        loadSectionDatas()
    }

    // MARK: - super method

    public override func leftButtonMethod() {
        NotificationCenter.default.post(name: .mk_ai_popToRootViewControllerNotification, object: nil)
    }

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDataFromDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Reading...", in: view, isPenetration: false)
        dataModel.readData(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.updateCellDatas()
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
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
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
        })
    }

    private func updateCellDatas() {
        let advPackModel = section4List[0]
        advPackModel.isOn = dataModel.advReport

        let filterModel = section5List[0]
        filterModel.dataListIndex = dataModel.filter

        let reportModel = section6List[0]
        reportModel.dataListIndex = dataModel.dataLen

        let strategyModel = section7List[0]
        strategyModel.dataListIndex = dataModel.strategy

        tableView.reloadData()
    }

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()
        loadSection3Datas()
        loadSection4Datas()
        loadSection5Datas()
        loadSection6Datas()
        loadSection7Datas()

        for _ in 0 ..< 8 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Scan&Report Strategies"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Bluetooth Filter Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Payload Contents Selection"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Alarm Payload Settings"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Advertising Packet Report Only"
        cellModel.noteMsg = "*If set to OFF, if no response packet is detected, the broadcast packet alone will not be considered to meet the filter conditions.(Only broadcast formats defined by MOKO are valid.)"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Duplicate Data Filter"
        cellModel.dataList = ["No", "MAC", "MAC+Data Type", "MAC+Raw Data"]
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Report Data Max Length"
        cellModel.dataList = ["Level 1", "Level 2"]
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 2
        cellModel.msg = "Data Retention Strategy"
        cellModel.buttonLabelFont = MKFont.font(12)
        cellModel.dataList = ["Current Cycle Priority", "Next Cycle Priority "]
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.noteMsg = "*Data retention strategy when the report interval isn't enough to upload all the data for the current reporting cycle."

        section7List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Bluetooth Gateway Settings"
        setNavTitleFont(MKFont.font(15))
        rightButton.setImage(MKAISwiftResource.icon(name: "ai_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 49))
        }
    }
}

// MARK: - UITableViewDelegate
extension MKAISwiftBleGatewayController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 4 {
            let cellModel = section4List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 5 {
            let cellModel = section5List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 6 {
            let cellModel = section6List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        if indexPath.section == 7 {
            let cellModel = section7List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Scan&Report Strategies
            let vc = MKLoRaSwiftScanReportController()
            vc.pageProtocol = MKAISwiftScanReportModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            // Bluetooth Filter Settings
            let vc = MKLoRaSwiftFilterSettingController()
            vc.pageProtocol = MKAISwiftFilterSettingModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            // Payload Content Selection
            let vc = MKLoRaSwiftPayloadContentController()
            vc.pageProtocol = MKAISwiftPayloadContentModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 3 && indexPath.row == 0 {
            // Alarm Payload Settings
            let vc = MKLoRaSwiftAlarmPayloadSettingsController()
            vc.pageProtocol = MKAISwiftAlarmPayloadSettingsModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftBleGatewayController: UITableViewDataSource {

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
        if section == 6 {
            return section6List.count
        }
        if section == 7 {
            return section7List.count
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        if indexPath.section == 3 {
            let cell = MKSwiftSettingTextCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            return cell
        }
        if indexPath.section == 4 {
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 5 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 6 {
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
        cell.dataModel = section7List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKAISwiftBleGatewayController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Advertising Packet Report Only
            dataModel.advReport = isOn
            let cellModel = section4List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前 cell 所在的 index
///   - dataListIndex: 点击按钮选中的 dataList 里面的 index
///   - value: dataList[dataListIndex]
extension MKAISwiftBleGatewayController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Duplicate Data Filter
            dataModel.filter = dataListIndex
            let cellModel = section5List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Report Data Max Length
            dataModel.dataLen = dataListIndex
            let cellModel = section6List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 2 {
            // Data Retention Strategy
            dataModel.strategy = dataListIndex
            let cellModel = section7List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
    }
}
