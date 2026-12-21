//
//  MKAISwiftBatteryConsumptionController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

/// 电池电量消耗页面（对应 OC `MKAIBatteryConsumptionController`）
public class MKAISwiftBatteryConsumptionController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKAISwiftBatteryInfoCellModel] = []

    private var section1List: [MKSwiftButtonMsgCellModel] = []

    private var section2List: [MKAISwiftBatteryInfoCellModel] = []

    private var section3List: [MKAISwiftBatteryInfoCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    private let dataModel = MKAISwiftBatteryConsumptionModel()

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDataFromDevice()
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

    // MARK: - 清除电池数据

    private func batteryReset() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {})

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.sendBatteryResetCommandToDevice()
        })

        let msg = "Are you sure to reset battery?"
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.showAlert(title: "Warning!", message: msg, notificationName: "mk_ai_needDismissAlert")
    }

    private func sendBatteryResetCommandToDevice() {
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: view, isPenetration: false)
        MKAISwiftInterface.ai_batteryReset(sucBlock: { [weak self] in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.section0List.removeAll()
            self.section1List.removeAll()
            self.section2List.removeAll()
            self.section3List.removeAll()
            self.headerList.removeAll()
            self.loadSectionDatas()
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

        for _ in 0..<4 {
            let headerModel = MKSwiftTableSectionLineHeaderModel()
            headerList.append(headerModel)
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKAISwiftBatteryInfoCellModel()
        cellModel.msg = "Current Cycle Battery Information:"
        cellModel.setValuesWithJSON(dataModel.currentInfo)

        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftButtonMsgCellModel()
        cellModel.index = 0
        cellModel.msg = "Battery Reset"
        cellModel.buttonTitle = "Reset"
        cellModel.noteMsg = "*After replace with the new battery, need to click \"Reset\", otherwise the low power prompt will be unnormal."
        cellModel.noteMsgColor = MKColor.rgb(102, 102, 102)
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKAISwiftBatteryInfoCellModel()
        cellModel.msg = "All Cycles Battery Information:"
        cellModel.setValuesWithJSON(dataModel.allInfo)

        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKAISwiftBatteryInfoCellModel()
        cellModel.msg = "Last Cycle Battery Information:"
        cellModel.setValuesWithJSON(dataModel.lastInfo)

        section3List.append(cellModel)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Battery Consumption Information"
        setNavTitleFont(MKFont.font(11))
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - UITableViewDelegate
extension MKAISwiftBatteryConsumptionController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 1 {
            let cellModel = section1List[indexPath.row]
            return cellModel.cellHeightWithContentWidth(MKScreen.width)
        }

        return 360
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        headerView.headerModel = headerList[section]
        return headerView
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftBatteryConsumptionController: UITableViewDataSource {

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

        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = MKAISwiftBatteryInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section0List[indexPath.row]
            return cell
        }
        if indexPath.section == 1 {
            let cell = MKSwiftButtonMsgCell.initCellWithTableView(tableView)
            cell.dataModel = section1List[indexPath.row]
            cell.delegate = self
            return cell
        }
        if indexPath.section == 2 {
            let cell = MKAISwiftBatteryInfoCell.initCellWithTableView(tableView)
            cell.dataModel = section2List[indexPath.row]
            return cell
        }
        let cell = MKAISwiftBatteryInfoCell.initCellWithTableView(tableView)
        cell.dataModel = section3List[indexPath.row]
        return cell
    }
}

// MARK: - MKSwiftButtonMsgCellDelegate
extension MKAISwiftBatteryConsumptionController: MKSwiftButtonMsgCellDelegate {

    /// 右侧按钮点击事件
    /// - Parameter index: 当前 cell 所在 index
    public func mk_buttonMsgCellButtonPressed(_ index: Int) {
        if index == 0 {
            //Battery Reset
            batteryReset()
            return
        }
    }
}
