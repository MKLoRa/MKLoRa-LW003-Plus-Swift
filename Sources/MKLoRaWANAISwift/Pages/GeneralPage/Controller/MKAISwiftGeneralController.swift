//
//  MKAISwiftGeneralController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKAISwiftGeneralController: MKSwiftBaseViewController {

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

    private var section4List: [MKSwiftTextFieldCellModel] = []

    private var section5List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var dataModel = MKAISwiftGeneralSettingsModel()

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
            let cellModel1 = self.section4List[0]
            cellModel1.textFieldValue = self.dataModel.interval

            let cellModel2 = self.section5List[0]
            cellModel2.isOn = self.dataModel.transfer

            self.tableView.reloadData()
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
            let cellModel = self.section5List[0]
            cellModel.isOn = !self.dataModel.transfer
            self.dataModel.transfer = !self.dataModel.transfer
            self.tableView.reloadData()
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
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "GPS Fix Function Settings"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "Bluetooth Broadcast Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "T&H Settings"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftSettingTextCellModel()
        cellModel.leftMsg = "3-Axis Setting"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Heartbeat Interval"
        cellModel.msgFont = MKFont.font(13)
        cellModel.textPlaceholder = "1 ~ 14400"
        cellModel.textFieldType = .realNumberOnly
        cellModel.maxLength = 5
        cellModel.unit = "Mins"
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Continuity Transfer Function"
        cellModel.msgFont = MKFont.font(13)
        cellModel.noteMsg = "*When the device encounters network disconnection or power failure, whether continue to transfer the data that hadn't been uploaded before when it is connected to the network or powered up again"
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section5List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "General Settings"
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
extension MKAISwiftGeneralController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 5 {
            let cellModel = section5List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(view.frame.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            //GPS Fix Function Settings
            let vc = MKLoRaSwiftGpsFixSettingsController()
            vc.pageProtocol = MKAISwiftGpsFixSettingsModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            //Bluetooth Broadcast Settings
            let vc = MKLoRaSwiftBleSettingsController()
            let model = MKAISwiftBleSettingsModel()
            model.settingsController = vc
            vc.pageProtocol = model
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 2 && indexPath.row == 0 {
            //T&H Settings
            let vc = MKLoRaSwiftTHSettingsController()
            vc.pageProtocol = MKAISwiftTHSettingsModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 3 && indexPath.row == 0 {
            //3-Axis Setting
            let vc = MKLoRaSwiftAxisSettingController()
            vc.pageProtocol = MKAISwiftAxisSettingModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftGeneralController: UITableViewDataSource {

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
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        }
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = section5List[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// @param index 当前cell所在的index
/// @param value 当前textField的值
extension MKAISwiftGeneralController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            //Heartbeat Interval
            dataModel.interval = textValue
            let cellModel = section4List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// @param isOn 当前开关状态
/// @param index 当前cell所在的index
extension MKAISwiftGeneralController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            //Continuity Transfer Function
            dataModel.transfer = isOn
            let cellModel = section5List[0]
            cellModel.isOn = isOn
            return
        }
    }
}
