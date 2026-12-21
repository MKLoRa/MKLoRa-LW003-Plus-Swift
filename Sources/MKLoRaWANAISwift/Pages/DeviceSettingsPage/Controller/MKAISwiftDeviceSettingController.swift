//
//  MKAISwiftDeviceSettingController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKAISwiftDeviceSettingController: MKSwiftBaseViewController {

    public var dataModel = MKAISwiftDeviceSettingModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []

    private var section1List: [MKSwiftNormalTextCellModel] = []

    private var section2List: [MKSwiftTextButtonCellModel] = []

    private var section3List: [MKSwiftTextSwitchCellModel] = []

    private var section4List: [MKSwiftTextFieldCellModel] = []

    private var section5List: [MKSwiftTextButtonCellModel] = []

    private var section6List: [MKSwiftNormalTextCellModel] = []

    private var section7List: [MKSwiftNormalTextCellModel] = []

    private var section8List: [MKSwiftNormalTextCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private lazy var timeZoneList: [String] = {
        ["UTC-12:00", "UTC-11:30", "UTC-11:00", "UTC-10:30", "UTC-10:00", "UTC-09:30",
         "UTC-09:00", "UTC-08:30", "UTC-08:00", "UTC-07:30", "UTC-07:00", "UTC-06:30",
         "UTC-06:00", "UTC-05:30", "UTC-05:00", "UTC-04:30", "UTC-04:00", "UTC-03:30",
         "UTC-03:00", "UTC-02:30", "UTC-02:00", "UTC-01:30", "UTC-01:00", "UTC-00:30",
         "UTC+00:00", "UTC+00:30", "UTC+01:00", "UTC+01:30", "UTC+02:00", "UTC+02:30",
         "UTC+03:00", "UTC+03:30", "UTC+04:00", "UTC+04:30", "UTC+05:00", "UTC+05:30",
         "UTC+06:00", "UTC+06:30", "UTC+07:00", "UTC+07:30", "UTC+08:00", "UTC+08:30",
         "UTC+09:00", "UTC+09:30", "UTC+10:00", "UTC+10:30", "UTC+11:00", "UTC+11:30",
         "UTC+12:00", "UTC+12:30", "UTC+13:00", "UTC+13:30", "UTC+14:00"]
    }()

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

    deinit {
        print("MKAISwiftDeviceSettingController 销毁")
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
            self.updateCellStates()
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

    private func updateCellStates() {
        let timeZoneModel = section2List[0]
        timeZoneModel.dataListIndex = dataModel.timeZone

        let lowPowerPayloadModel = section3List[0]
        lowPowerPayloadModel.isOn = dataModel.lowPowerPayload

        let reportIntervalModel = section4List[0]
        reportIntervalModel.textFieldValue = dataModel.lowPowerReportInterval

        let promptModel = section5List[0]
        promptModel.dataListIndex = dataModel.prompt
        promptModel.noteMsg = "*When the battery is less than or equal to \(promptModel.dataList[dataModel.prompt]), the red LED will flash once every 30 seconds."

        tableView.reloadData()

        // 让MKPickView消失
        NotificationCenter.default.post(name: Notification.Name("mk_swift_dismissPickView"),
                                        object: nil,
                                        userInfo: nil)
    }

    // MARK: - 恢复出厂设置

    private func factoryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendResetCommandToDevice()
        })
        let msg = "After factory reset,all the data will be reseted to the factory values."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Factory Reset",
                            message: msg,
                            notificationName: Notification.Name.mk_ai_needDismissAlert.rawValue)
    }

    private func sendResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKAISwiftInterface.ai_factoryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Factory reset successfully!Please reconnect the device.")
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
        loadSection6Datas()
        loadSection7Datas()
        loadSection8Datas()

        for _ in 0 ..< 9 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Local Data Sync"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Indicator Settings"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 0
        cellModel.msg = "Current Time Zone"
        cellModel.dataList = timeZoneList
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftTextSwitchCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Payload"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel = MKSwiftTextFieldCellModel()
        cellModel.index = 0
        cellModel.msg = "Low-power Report Interval"
        cellModel.maxLength = 3
        cellModel.unit = "x30mins"
        cellModel.textPlaceholder = "1 ~ 255"
        cellModel.textFieldType = .realNumberOnly
        section4List.append(cellModel)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftTextButtonCellModel()
        cellModel.index = 1
        cellModel.msg = "Low Power Prompt"
        cellModel.dataList = ["10%", "20%", "30%", "40%", "50%"]
        cellModel.noteMsg = "*When the battery is less than or equal to 10%, the red LED will flash once every 30 seconds."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        cellModel.dataListIndex = 1
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "ON/OFF Settings"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Device Information"
        section7List.append(cellModel)
    }

    private func loadSection8Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Factory Reset"
        section8List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Settings"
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
extension MKAISwiftDeviceSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 5 {
            let cellModel = section5List[0]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }
        return 44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 4 || section == 5 {
            return 0
        }
        return 10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 && indexPath.row == 0 {
            // Local Data Sync
            let vc = MKLoRaSwiftSynDataController()
            vc.pageProtocol = MKAISwiftSynDataModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 1 && indexPath.row == 0 {
            // Indicator Settings
            let vc = MKAISwiftIndicatorSettingController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            // ON/OFF Settings
            let vc = MKAISwiftOnOffSettingsController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 7 && indexPath.row == 0 {
            // Device Info
            let vc = MKAISwiftDeviceInfoController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 8 && indexPath.row == 0 {
            // 恢复出厂设置
            factoryReset()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftDeviceSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        switch section {
        case 0:
            return section0List.count
        case 1:
            return section1List.count
        case 2:
            return section2List.count
        case 3:
            return section3List.count
        case 4:
            return section4List.count
        case 5:
            return (MKAISwiftConnectModel.shared.deviceType == "10") ? 0 : section5List.count
        case 6:
            return section6List.count
        case 7:
            return section7List.count
        case 8:
            return section8List.count
        default:
            return 0
        }
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        switch indexPath.section {
        case 0:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        case 1:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            return cell
        case 2:
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            cell.delegate = self
            return cell
        case 3:
            let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
            cell.dataModel = section3List[indexPath.row]
            cell.delegate = self
            return cell
        case 4:
            let cell = MKSwiftTextFieldCell.initCellWithTableView(tableView)
            cell.dataModel = section4List[indexPath.row]
            cell.delegate = self
            return cell
        case 5:
            let cell = MKSwiftTextButtonCell.initCellWithTableView(tableView)
            cell.dataModel = section5List[indexPath.row]
            cell.delegate = self
            return cell
        case 6:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section6List[indexPath.row]
            return cell
        case 7:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section7List[indexPath.row]
            return cell
        default:
            let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
            cell.dataModel = section8List[indexPath.row]
            return cell
        }
    }
}

// MARK: - MKSwiftTextButtonCellDelegate
/// 右侧按钮点击触发的回调事件
/// - Parameters:
///   - index: 当前cell所在的index
///   - dataListIndex: 点击按钮选中的dataList里面的index
///   - value: dataList[dataListIndex]
extension MKAISwiftDeviceSettingController: MKSwiftTextButtonCellDelegate {

    public func MKSwiftTextButtonCellSelected(index: Int, dataListIndex: Int, value: String) {
        if index == 0 {
            // Current Time Zone
            dataModel.timeZone = dataListIndex
            let cellModel = section2List[0]
            cellModel.dataListIndex = dataListIndex
            return
        }
        if index == 1 {
            // Low Power Prompt
            dataModel.prompt = dataListIndex
            let cellModel = section5List[0]
            cellModel.dataListIndex = dataListIndex
            cellModel.noteMsg = "*When the battery is less than or equal to \(cellModel.dataList[dataListIndex]), the red LED will flash once every 30 seconds."
            return
        }
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKAISwiftDeviceSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power Payload
            dataModel.lowPowerPayload = isOn
            let cellModel = section3List[0]
            cellModel.isOn = isOn
            return
        }
    }
}

// MARK: - MKSwiftTextFieldCellDelegate
/// textField内容发送改变时的回调事件
/// - Parameters:
///   - index: 当前cell所在的index
///   - value: 当前textField的值
extension MKAISwiftDeviceSettingController: MKSwiftTextFieldCellDelegate {

    public func mkDeviceTextCellValueChanged(_ index: Int, textValue: String) {
        if index == 0 {
            dataModel.lowPowerReportInterval = textValue
            let cellModel = section4List[0]
            cellModel.textFieldValue = textValue
            return
        }
    }
}
