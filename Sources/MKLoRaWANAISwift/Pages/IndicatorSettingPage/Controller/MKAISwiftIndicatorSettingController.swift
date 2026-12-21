//
//  MKAISwiftIndicatorSettingController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI

public class MKAISwiftIndicatorSettingController: MKSwiftBaseViewController {

    public var dataModel = MKAISwiftIndicatorSettingModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftTextSwitchCellModel] = []

    private var section1List: [MKSwiftTextSwitchCellModel] = []

    private var section2List: [MKSwiftTextSwitchCellModel] = []

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    deinit {
        print("MKAISwiftIndicatorSettingController 销毁")
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        readDatasFromDevice()
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        saveDataToDevice()
    }

    // MARK: - interface

    private func readDatasFromDevice() {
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

    // MARK: - loadSectionDatas

    private func loadSectionDatas() {
        loadSection0Datas()
        loadSection1Datas()
        loadSection2Datas()

        for _ in 0 ..< 3 {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 0
        cellModel1.msg = "Low-power"
        cellModel1.isOn = dataModel.lowPower
        section0List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 1
        cellModel2.msg = "Charging Fully charged"
        cellModel2.isOn = dataModel.charging
        section0List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 2
        cellModel3.msg = "Fully charged"
        cellModel3.isOn = dataModel.fullCharged
        section0List.append(cellModel3)
    }

    private func loadSection1Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 3
        cellModel1.msg = "Bluetooth Broadcast"
        cellModel1.isOn = dataModel.broadcast
        section1List.append(cellModel1)
    }

    private func loadSection2Datas() {
        let cellModel1 = MKSwiftTextSwitchCellModel()
        cellModel1.index = 4
        cellModel1.msg = "In Fix"
        cellModel1.isOn = dataModel.inFix
        section2List.append(cellModel1)

        let cellModel2 = MKSwiftTextSwitchCellModel()
        cellModel2.index = 5
        cellModel2.msg = "Fix Successful"
        cellModel2.isOn = dataModel.fixSuccess
        section2List.append(cellModel2)

        let cellModel3 = MKSwiftTextSwitchCellModel()
        cellModel3.index = 6
        cellModel3.msg = "Fail to Fix"
        cellModel3.isOn = dataModel.fixFailed
        section2List.append(cellModel3)
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Indicator Settings"
        rightButton.setImage(MKAISwiftResource.icon(name: "ai_slotSaveIcon"), for: .normal)
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }

    // MARK: - Private method

    private func listForSection(_ section: Int) -> [MKSwiftTextSwitchCellModel] {
        if section == 0 {
            return section0List
        }
        if section == 1 {
            return section1List
        }
        if section == 2 {
            return section2List
        }
        return []
    }
}

// MARK: - UITableViewDelegate
extension MKAISwiftIndicatorSettingController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        10
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let header = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        header.headerModel = headerList[section]
        return header
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftIndicatorSettingController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        headerList.count
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        listForSection(section).count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKSwiftTextSwitchCell.initCellWithTableView(tableView)
        cell.dataModel = listForSection(indexPath.section)[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftTextSwitchCellDelegate
/// 开关状态发生改变了
/// - Parameters:
///   - isOn: 当前开关状态
///   - index: 当前 cell 所在的 index
extension MKAISwiftIndicatorSettingController: MKSwiftTextSwitchCellDelegate {

    public func MKSwiftTextSwitchCellStatusChanged(isOn: Bool, index: Int) {
        if index == 0 {
            // Low-power
            dataModel.lowPower = isOn
            let cellModel = section0List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 1 {
            // Charging Fully charged
            dataModel.charging = isOn
            let cellModel = section0List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 2 {
            // Fully charged
            dataModel.fullCharged = isOn
            let cellModel = section0List[2]
            cellModel.isOn = isOn
            return
        }
        if index == 3 {
            // Bluetooth Broadcast
            dataModel.broadcast = isOn
            let cellModel = section1List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 4 {
            // In Fix
            dataModel.inFix = isOn
            let cellModel = section2List[0]
            cellModel.isOn = isOn
            return
        }
        if index == 5 {
            // Fix Successful
            dataModel.fixSuccess = isOn
            let cellModel = section2List[1]
            cellModel.isOn = isOn
            return
        }
        if index == 6 {
            // Fail to Fix
            dataModel.fixFailed = isOn
            let cellModel = section2List[2]
            cellModel.isOn = isOn
            return
        }
    }
}
