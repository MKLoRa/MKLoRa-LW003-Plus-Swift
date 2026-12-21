//
//  MKAISwiftScanController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

private let mk_ai_scanLocalPasswordKey = "mk_ai_passwordKey"

private let mk_ai_scanSearchButtonHeight: CGFloat = 40

private let mk_ai_scanRefreshInterval: TimeInterval = 0.5

private let mk_ai_scanRefreshAnimationKey = "mk_refreshAnimationKey"

/// 扫描页面（对应 OC `MKAIScanController`）
public class MKAISwiftScanController: MKSwiftBaseViewController {

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = .white
        tableView.delegate = self
        tableView.dataSource = self

        tableView.layer.masksToBounds = true
        tableView.layer.borderColor = UIColor.clear.cgColor
        tableView.layer.cornerRadius = 6
        return tableView
    }()

    private lazy var buttonModel: MKSwiftSearchButtonDataModel = {
        let buttonModel = MKSwiftSearchButtonDataModel()
        buttonModel.placeholder = "Edit Filter"
        buttonModel.minSearchRssi = -127
        buttonModel.searchRssi = -127
        return buttonModel
    }()

    private lazy var searchButton: MKSwiftSearchButton = {
        let searchButton = MKSwiftSearchButton()
        searchButton.delegate = self
        return searchButton
    }()

    private lazy var refreshButton: UIButton = {
        let refreshButton = UIButton(type: .custom)
        refreshButton.addTarget(self, action: #selector(refreshButtonPressed), for: .touchUpInside)
        return refreshButton
    }()

    private lazy var refreshIcon: UIImageView = {
        let refreshIcon = UIImageView()
        refreshIcon.image = MKAISwiftResource.icon(name: "ai_scan_refreshIcon")
        return refreshIcon
    }()

    /// 数据源
    private var dataList: [MKAISwiftScanPageModel] = []

    private var scanTimer: DispatchSourceTimer?

    /// 定时刷新
    nonisolated(unsafe) private var observerRef: CFRunLoopObserver?

    /// 扫描到新的设备不能立即刷新列表，降低刷新频率
    private var isNeedRefresh: Bool = false

    /// 保存当前密码输入框 ascii 字符部分
    private var asciiText: String = ""

    deinit {
        NotificationCenter.default.removeObserver(self)
        // 移除 runloop 的监听
        if let observerRef = observerRef {
            CFRunLoopRemoveObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
        MKAISwiftCentralManager.shared.stopScan()
        MKAISwiftCentralManager.removeFromCentralList()
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        searchButton.dataModel = buttonModel
        runloopObserver()
        MKAISwiftCentralManager.shared.delegate = self
        perform(#selector(showCentralStatus), with: nil, afterDelay: 0.5)
    }

    // MARK: - super method

    public override func rightButtonMethod() {
        let controller = MKAISwiftModuleRouter.aboutController()
        navigationController?.pushViewController(controller, animated: true)
    }

    // MARK: - event method

    @objc private func refreshButtonPressed() {
        if MKAISwiftCentralManager.shared.centralStatus() != .enable {
            view.showCentralToast("The current system of bluetooth is not available!")
            return
        }
        refreshButton.isSelected.toggle()
        refreshIcon.layer.removeAnimation(forKey: mk_ai_scanRefreshAnimationKey)
        if !refreshButton.isSelected {
            // 停止扫描
            MKAISwiftCentralManager.shared.stopScan()
            scanTimer?.cancel()
            scanTimer = nil
            return
        }
        dataList.removeAll()
        tableView.reloadData()
        // 刷新顶部设备数量
        defaultTitle = "DEVICE(\(dataList.count))"
        refreshIcon.layer.add(refreshAnimation(2), forKey: mk_ai_scanRefreshAnimationKey)
        scanTimerRun()
    }

    // MARK: - notice method

    @objc private func showCentralStatus() {
        if MKAISwiftCentralManager.shared.centralStatus() != .enable {
            let msg = "The current system of bluetooth is not available!"
            let cancelAction = MKSwiftAlertViewAction(title: "OK", handler: {

            })
            let alertView = MKSwiftAlertView()
            alertView.addAction(cancelAction)
            alertView.showAlert(title: "Dismiss", message: msg, notificationName: "")
            return
        }
        refreshButtonPressed()
    }

    // MARK: - 刷新

    @objc private func startScanDevice() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    private func scanTimerRun() {
        scanTimer?.cancel()
        MKAISwiftCentralManager.shared.startScan()
        let scanTimer = DispatchSource.makeTimerSource(queue: DispatchQueue.global())
        // 开始时间、间隔时间
        scanTimer.schedule(deadline: .now() + 60, repeating: 60)
        scanTimer.setEventHandler { [weak self] in
            guard let self = self else { return }
            MKAISwiftCentralManager.shared.stopScan()
            self.needRefreshList()
        }
        scanTimer.resume()
        self.scanTimer = scanTimer
    }

    private func needRefreshList() {
        // 标记需要刷新
        isNeedRefresh = true
        // 唤醒 runloop
        CFRunLoopWakeUp(CFRunLoopGetMain())
    }

    private func runloopObserver() {
        var timeInterval: TimeInterval = Date().timeIntervalSince1970
        observerRef = CFRunLoopObserverCreateWithHandler(kCFAllocatorDefault,
                                                         CFRunLoopActivity.allActivities.rawValue,
                                                         true,
                                                         0) { [weak self] _, activity in
            guard activity == .beforeWaiting else { return }
            // runloop 空闲的时候刷新需要处理的列表，但是需要控制刷新频率
            let currentInterval = Date().timeIntervalSince1970
            if currentInterval - timeInterval < mk_ai_scanRefreshInterval {
                return
            }
            timeInterval = currentInterval
            self?.refreshListIfNeeded()
        }
        // 添加监听，模式为 kCFRunLoopCommonModes
        if let observerRef = observerRef {
            CFRunLoopAddObserver(CFRunLoopGetCurrent(), observerRef, .commonModes)
        }
    }

    private func refreshListIfNeeded() {
        guard isNeedRefresh else { return }
        dataList.sort { $0.rssi > $1.rssi }
        for (index, dataModel) in dataList.enumerated() {
            dataModel.index = index
        }
        tableView.reloadData()
        defaultTitle = "DEVICE(\(dataList.count))"
        isNeedRefresh = false
    }

    private func updateDataWithScanModel(_ scanDataModel: MKAISwiftScanPageModel) {
        if MKValid.isStringValid(buttonModel.searchKey) {
            // 过滤设备名字和 mac 地址
            filterTrackerDataWithSearchName(scanDataModel)
            return
        }
        if buttonModel.searchRssi > buttonModel.minSearchRssi {
            // 开启 rssi 过滤
            if scanDataModel.rssi >= buttonModel.searchRssi {
                processTrackerData(scanDataModel)
            }
            return
        }
        processTrackerData(scanDataModel)
    }

    /// 通过设备名称和 mac 地址过滤设备，这个时候肯定开启了 rssi
    private func filterTrackerDataWithSearchName(_ scanDataModel: MKAISwiftScanPageModel) {
        if scanDataModel.rssi < buttonModel.searchRssi {
            return
        }
        let searchKey = (buttonModel.searchKey ?? "").uppercased()
        let deviceName = scanDataModel.deviceName.uppercased()
        let macAddress = scanDataModel.macAddress.replacingOccurrences(of: ":", with: "").uppercased()
        if deviceName.contains(searchKey) || macAddress.contains(searchKey) {
            // 如果 mac 地址和设备名称包含搜索条件，则加入
            processTrackerData(scanDataModel)
        }
    }

    private func processTrackerData(_ scanDataModel: MKAISwiftScanPageModel) {
        // 查看数据源中是否已经存在相关设备
        let contain = dataList.contains { $0.macAddress == scanDataModel.macAddress }
        if contain {
            // 如果是已经存在了，替换
            dataExistDataSource(scanDataModel)
            return
        }
        // 不存在，则加入
        dataNoExistDataSource(scanDataModel)
    }

    /// 将扫描到的设备加入到数据源
    private func dataNoExistDataSource(_ scanDataModel: MKAISwiftScanPageModel) {
        dataList.append(scanDataModel)
        scanDataModel.index = (dataList.count - 1)
        scanDataModel.scanTime = "N/A"
        scanDataModel.lastScanDate = MKApp.timeStamp
        needRefreshList()
    }

    /// 如果是已经存在了，直接替换
    private func dataExistDataSource(_ scanDataModel: MKAISwiftScanPageModel) {
        var currentIndex = 0
        for (index, dataModel) in dataList.enumerated() {
            if dataModel.macAddress == scanDataModel.macAddress {
                currentIndex = index
                break
            }
        }
        let dataModel = dataList[currentIndex]
        let interval = (Int(MKApp.timeStamp) ?? 0) - (Int(dataModel.lastScanDate) ?? 0)
        scanDataModel.scanTime = "<->" + "\(interval * 1000)" + "ms"
        scanDataModel.lastScanDate = MKApp.timeStamp
        scanDataModel.index = currentIndex
        dataList[currentIndex] = scanDataModel
        needRefreshList()
    }

    // MARK: - 连接部分

    private func connectDeviceWithModel(_ scanDataModel: MKAISwiftScanPageModel) {
        // 停止扫描
        refreshIcon.layer.removeAnimation(forKey: mk_ai_scanRefreshAnimationKey)
        MKAISwiftCentralManager.shared.stopScan()
        scanTimer?.cancel()
        scanTimer = nil

        if !scanDataModel.needPassword {
            // 免密登录
            connectDeviceWithDataModel(scanDataModel)
            return
        }

        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: { [weak self] in
            guard let self = self else { return }
            self.refreshButton.isSelected = false
            self.refreshButtonPressed()
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            guard let self = self else { return }
            self.connectDeviceWithDataModel(scanDataModel)
        })
        let localPassword = UserDefaults.standard.string(forKey: mk_ai_scanLocalPasswordKey) ?? ""
        asciiText = localPassword
        let textField = MKSwiftAlertViewTextField(textValue: MKValid.safeString(localPassword),
                                                  placeholder: "The password is 8 characters.",
                                                  textFieldType: .normal,
                                                  maxLength: 8,
                                                  handler: { [weak self] text in
            guard let self = self else { return }
            self.asciiText = text
        })

        let msg = "Please enter connection password."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(textField)
        alertView.showAlert(title: "Enter password",
                            message: msg,
                            notificationName: Notification.Name.mk_ai_needDismissAlert.rawValue)
    }

    private func connectDeviceWithDataModel(_ scanDataModel: MKAISwiftScanPageModel) {
        let password = asciiText
        if scanDataModel.needPassword && password.count != 8 {
            view.showCentralToast("The password should be 8 characters.")
            return
        }
        guard let peripheral = scanDataModel.peripheral else { return }
        MKSwiftHudManager.shared.showHUD(with: "Connecting...", in: view, isPenetration: false)
        MKAISwiftConnectModel.shared.connectDevice(peripheral,
                                                   password: (scanDataModel.needPassword ? password : ""),
                                                   deviceType: scanDataModel.deviceType,
                                                   sucBlock: { [weak self] in
            guard let self = self else { return }
            if scanDataModel.needPassword
                && MKValid.isStringValid(self.asciiText)
                && self.asciiText.count == 8 {
                UserDefaults.standard.set(self.asciiText, forKey: mk_ai_scanLocalPasswordKey)
            }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast("Time sync completed!")
            self.configParams()
            self.perform(#selector(self.pushTabBarPage), with: nil, afterDelay: 0.6)
        }, failedBlock: { [weak self] error in
            guard let self = self else { return }
            MKSwiftHudManager.shared.hide()
            self.view.showCentralToast(error.userInfo["errorInfo"] as? String ?? "")
            self.connectFailed()
        })
    }

    private func configParams() {
        // 读取设备存储的扫描信息页面，左上角输入框显示的用户输入的读取多少天的数据
        UserDefaults.standard.set("", forKey: "ai_readRecordDataDayNumKey")
        // 读取设备存储的扫描信息页面，显示的设备总共存储了多少条的扫描数据
        UserDefaults.standard.set("", forKey: "ai_recordDataTotalSumKey")

        _ = MKLoRaSwiftSyncDatabaseManager.clearDataTable(databaseName: "LoRaWANBVDB",
                                                          tableName: "LoRaWANBVTable")
        _ = MKLoRaSwiftSyncDatabaseManager.initDataBase(databaseName: "LoRaWANBVDB",
                                                        tableName: "LoRaWANBVTable")
    }

    @objc private func pushTabBarPage() {
        let vc = MKAISwiftTabBarController()
        vc.modalPresentationStyle = .fullScreen
        present(vc, animated: true) { [weak self] in
            guard let self = self else { return }
            vc.afDelegate = self
        }
    }

    private func connectFailed() {
        refreshButton.isSelected = false
        refreshButtonPressed()
    }

    // MARK: - UI

    private func loadSubViews() {
        view.backgroundColor = MKColor.rgb(237, 243, 250)
        rightButton.setImage(MKAISwiftResource.icon(name: "ai_scanRightAboutIcon"), for: .normal)
        defaultTitle = "DEVICE(0)"

        let topView = UIView()
        topView.backgroundColor = MKColor.rgb(237, 243, 250)
        view.addSubview(topView)

        topView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.height.equalTo(mk_ai_scanSearchButtonHeight + 2 * 15)
        }

        refreshButton.addSubview(refreshIcon)
        topView.addSubview(refreshButton)

        refreshIcon.snp.makeConstraints { make in
            make.centerX.equalTo(refreshButton)
            make.centerY.equalTo(refreshButton)
            make.width.equalTo(22)
            make.height.equalTo(22)
        }
        refreshButton.snp.makeConstraints { make in
            make.right.equalTo(-15)
            make.width.equalTo(40)
            make.top.equalTo(15)
            make.height.equalTo(40)
        }

        topView.addSubview(searchButton)
        searchButton.snp.makeConstraints { make in
            make.left.equalTo(15)
            make.right.equalTo(refreshButton.snp.left).offset(-10)
            make.top.equalTo(15)
            make.height.equalTo(mk_ai_scanSearchButtonHeight)
        }

        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.equalTo(10)
            make.right.equalTo(-10)
            make.top.equalTo(topView.snp.bottom)
            make.bottom.equalTo(view).offset(-(MKLayout.safeAreaBottom + 5))
        }
    }

    // MARK: - Private method

    private func refreshAnimation(_ duration: CFTimeInterval) -> CABasicAnimation {
        let transformAnima = CABasicAnimation(keyPath: "transform.rotation.z")
        transformAnima.duration = duration
        transformAnima.fromValue = 0
        transformAnima.toValue = 2 * Double.pi
        transformAnima.autoreverses = false
        transformAnima.repeatCount = .greatestFiniteMagnitude
        transformAnima.isRemovedOnCompletion = false
        return transformAnima
    }
}

// MARK: - UITableViewDelegate

extension MKAISwiftScanController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        105
    }
}

// MARK: - UITableViewDataSource

extension MKAISwiftScanController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        1
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        dataList.count
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = MKAISwiftScanPageCell.initCellWithTableView(tableView)
        cell.dataModel = dataList[indexPath.row]
        cell.delegate = self
        return cell
    }
}

// MARK: - MKSwiftSearchButtonDelegate

extension MKAISwiftScanController: MKSwiftSearchButtonDelegate {

    public func mk_scanSearchButtonMethod() {
        MKSwiftSearchConditionsView.show(searchKey: buttonModel.searchKey,
                                         rssi: buttonModel.searchRssi,
                                         minRssi: -127,
                                         searchBlock: { [weak self] searchKey, searchRssi in
            guard let self = self else { return }
            self.buttonModel.searchRssi = searchRssi
            self.buttonModel.searchKey = searchKey ?? ""
            self.searchButton.dataModel = self.buttonModel

            self.refreshButton.isSelected = false
            self.refreshButtonPressed()
        })
    }

    public func mk_scanSearchButtonClearMethod() {
        buttonModel.searchRssi = -127
        buttonModel.searchKey = ""
        refreshButton.isSelected = false
        refreshButtonPressed()
    }
}

// MARK: - MKAISwiftCentralManagerScanDelegate

extension MKAISwiftScanController: MKAISwiftCentralManagerScanDelegate {

    public func mk_ai_receiveDevice(_ deviceModel: [String: Any]) {
        let model = MKAISwiftScanPageModel.mk_modelWithJSON(deviceModel)
        updateDataWithScanModel(model)
    }

    public func mk_ai_stopScan() {
        // 如果是左上角在动画，则停止动画
        if refreshButton.isSelected {
            refreshIcon.layer.removeAnimation(forKey: mk_ai_scanRefreshAnimationKey)
            refreshButton.isSelected = false
        }
    }
}

// MARK: - MKAISwiftScanPageCellDelegate

extension MKAISwiftScanController: MKAISwiftScanPageCellDelegate {

    public func ai_scanCellConnectButtonPressed(_ index: Int) {
        guard index < dataList.count else { return }
        connectDeviceWithModel(dataList[index])
    }
}

// MARK: - MKAISwiftTabBarControllerDelegate

extension MKAISwiftScanController: MKAISwiftTabBarControllerDelegate {

    public func mk_ai_needResetScanDelegate(_ need: Bool) {
        if need {
            MKAISwiftCentralManager.shared.delegate = self
        }
        perform(#selector(startScanDevice), with: nil, afterDelay: (need ? 1 : 0.1))
    }
}
