//
//  MKAISwiftDeviceInfoController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit
import SnapKit
import MessageUI

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

/// 设备信息页面（对应 OC `MKAIDeviceInfoController`）
///
/// OC 通过继承 `MKLoRaDeviceInfoController` 复用了公共的设备信息列表，
/// Swift 公共库的 `MKLoRaSwiftDeviceInfoController` 未开放继承（public 非 open），
/// 这里等价还原 OC 公共控制器的列表结构，并叠加 AF 自己的入口（DFU、电量消耗、Debugger、Decoder Export、自检）。
public class MKAISwiftDeviceInfoController: MKSwiftBaseViewController {

    private let dataModel = MKAISwiftDeviceInfoModel()

    private lazy var tableView: MKSwiftBaseTableView = {
        let tableView = MKSwiftBaseTableView(frame: .zero, style: .plain)
        tableView.backgroundColor = MKColor.rgb(242, 242, 242)
        tableView.delegate = self
        tableView.dataSource = self
        return tableView
    }()

    private var section0List: [MKSwiftNormalTextCellModel] = []      // Software
    private var section1List: [MKSwiftDeviceInfoDfuCellModel] = []   // Firmware
    private var section2List: [MKSwiftNormalTextCellModel] = []      // Hardware
    private var section3List: [MKSwiftNormalTextCellModel] = []      // Battery Voltage
    private var section4List: [MKSwiftNormalTextCellModel] = []      // MAC / Product / Manufacture
    private var section5List: [MKSwiftNormalTextCellModel] = []      // Battery Consumption
    private var section6List: [MKSwiftNormalTextCellModel] = []      // Debugger Mode
    private var section7List: [MKSwiftNormalTextCellModel] = []      // Decoder Export

    private var headerList: [MKSwiftTableSectionLineHeaderModel] = []

    /// 进入 DFU 页面返回后不再读取数据
    private var isDfuModel: Bool = false

    deinit {
        if dataModel.deviceInfoPageShouldObserveDFUNotification() {
            NotificationCenter.default.removeObserver(self)
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubViews()
        loadSectionDatas()

        // 三击手势 - Selftest 入口
        let gesture = UITapGestureRecognizer(target: self, action: #selector(handleTripleTap))
        gesture.numberOfTapsRequired = 3
        view.addGestureRecognizer(gesture)

        // 业务如果有 DFU 流程，监听通知
        guard dataModel.deviceInfoPageShouldObserveDFUNotification() else {
            return
        }
        var notificationName = "mk_loraModule_deviceInfo_startDfuProcessNotification"
        if let customName = dataModel.deviceInfoPageStartDfuNotificationName(),
           MKValid.isStringValid(customName) {
            notificationName = customName
        }
        NotificationCenter.default.addObserver(self,
                                               selector: #selector(deviceStartDFUProcess),
                                               name: NSNotification.Name(notificationName),
                                               object: nil)
    }

    public override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        if !isDfuModel {
            readDataFromDevice()
        }
        isDfuModel = false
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

    private func updateCellDatas() {
        if MKValid.isStringValid(dataModel.software) {
            section0List[0].rightMsg = dataModel.software
        }
        if MKValid.isStringValid(dataModel.firmware) {
            section1List[0].rightMsg = dataModel.firmware
        }
        if MKValid.isStringValid(dataModel.hardware) {
            section2List[0].rightMsg = dataModel.hardware
        }
        if MKValid.isStringValid(dataModel.voltage) {
            var displayText: String?
            if let text = dataModel.deviceInfoPageVoltageDisplayText(), MKValid.isStringValid(text) {
                displayText = text
            }
            if !MKValid.isStringValid(displayText) {
                displayText = dataModel.voltage + "mV"
            }
            section3List[0].rightMsg = displayText ?? ""
        }
        if MKValid.isStringValid(dataModel.macAddress) {
            section4List[0].rightMsg = dataModel.macAddress
        }
        if MKValid.isStringValid(dataModel.productMode) {
            section4List[1].rightMsg = dataModel.productMode
        }
        if MKValid.isStringValid(dataModel.manu) {
            section4List[2].rightMsg = dataModel.manu
        }

        tableView.reloadData()

        NotificationCenter.default.post(name: NSNotification.Name("mk_customUIModule_dismissPickView"),
                                        object: nil,
                                        userInfo: nil)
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

        // section 对应 header（部分 section header height = 0）
        let sectionCount = 7 + (dataModel.supportDecoderExport ? 1 : 0)
        for _ in 0..<sectionCount {
            headerList.append(MKSwiftTableSectionLineHeaderModel())
        }

        tableView.reloadData()
    }

    private func loadSection0Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Software Version"
        section0List.append(cellModel)
    }

    private func loadSection1Datas() {
        let cellModel = MKSwiftDeviceInfoDfuCellModel()
        cellModel.index = 0
        cellModel.leftMsg = "Firmware Version"
        cellModel.rightButtonTitle = "DFU"
        section1List.append(cellModel)
    }

    private func loadSection2Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Hardware Version"
        section2List.append(cellModel)
    }

    private func loadSection3Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.leftMsg = "Battery Voltage"
        section3List.append(cellModel)
    }

    private func loadSection4Datas() {
        let cellModel1 = MKSwiftNormalTextCellModel()
        cellModel1.leftMsg = "MAC Address"
        section4List.append(cellModel1)

        let cellModel2 = MKSwiftNormalTextCellModel()
        cellModel2.leftMsg = "Product Model"
        section4List.append(cellModel2)

        let cellModel3 = MKSwiftNormalTextCellModel()
        cellModel3.leftMsg = "Manufacture"
        section4List.append(cellModel3)
    }

    private func loadSection5Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Battery Consumption Information"
        section5List.append(cellModel)
    }

    private func loadSection6Datas() {
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Debugger Mode"
        section6List.append(cellModel)
    }

    private func loadSection7Datas() {
        guard dataModel.supportDecoderExport else { return }
        let cellModel = MKSwiftNormalTextCellModel()
        cellModel.showRightIcon = true
        cellModel.leftMsg = "Decoder Export"
        section7List.append(cellModel)
    }

    // MARK: - event method

    @objc private func deviceStartDFUProcess() {
        isDfuModel = true
    }

    @objc private func handleTripleTap() {
        let vc = MKAISwiftSelftestController()
        navigationController?.pushViewController(vc, animated: true)
    }

    // MARK: - export decoder

    private func exportDecoder() {
        MKSwiftHudManager.shared.showHUD(with: "Loading...", in: view, isPenetration: false)
        let parameters: [String: Int] = [
            "iBeaconFlag": dataModel.beaconContent,
            "EddystoneUIDFlag": dataModel.uidContent,
            "EddystoneURLFlag": dataModel.urlContent,
            "EddystoneTLMFlag": dataModel.tlmContent,
            "BXPiBeaconFlag": dataModel.bxpBeaconContent,
            "BXPDeviceInfoFlag": dataModel.bxpDeviceInfoContent,
            "BXPACCFlag": dataModel.bxpAccContent,
            "BXPTHFlag": dataModel.bxpTHContent,
            "BXPButtonFlag": dataModel.bxpBtnContent,
            "BXPTagFlag": dataModel.bxpTSContent,
            "OtherTypeFlag": dataModel.otherContent,
            "BXPPirFlag": dataModel.bxpPirContent,
            "BXPTofFlag": dataModel.bxpTofContent
        ]
        // 2. 生成纯参数TXT内容
        let configContent = generateFullJSTXT(with: parameters)
        let txtFilePath = saveConfigTXT(configContent)
        MKSwiftHudManager.shared.hide()
        sendConfigFileByEmail(txtFilePath)
    }

    // MARK: - 参数提取与替换

    private func generateFullJSTXT(with parameters: [String: Int]) -> String {
        // 1. 读取原始JS文件全部内容
        guard let jsPath = loadJsPath(), MKValid.isStringValid(jsPath) else {
            print("[MKAISwiftDeviceInfoController] loadJsPath returned nil, bundle not found")
            return ""
        }

        // 2. 读取原始JS内容
        guard let jsContent = try? String(contentsOfFile: jsPath, encoding: .utf8) else {
            print("[MKAISwiftDeviceInfoController] Failed to read JS file at: \(jsPath)")
            return ""
        }
        let mutableContent = NSMutableString(string: jsContent)

        // 3. 定义参数替换字典（包含所有可能的参数格式）
        let paramReplacements: [String: String] = [
            "iBeaconFlag": "(0x01FF|\\d+)",
            "EddystoneUIDFlag": "(0xFF|\\d+)",
            "EddystoneURLFlag": "(0x7F|\\d+)",
            "EddystoneTLMFlag": "(0x03FF|\\d+)",
            "BXPiBeaconFlag": "(0x07FF|\\d+)",
            "BXPDeviceInfoFlag": "(0x1FFF|\\d+)",
            "BXPACCFlag": "(0x1FFF|\\d+)",
            "BXPTHFlag": "(0x07FF|\\d+)",
            "BXPButtonFlag": "(0x03FFFF|\\d+)",
            "BXPTagFlag": "(0x0FFF|\\d+)",
            "OtherTypeFlag": "(0x1F|\\d+)",
            "BXPPirFlag": "(0x3FFF|\\d+)",
            "BXPTofFlag": "(0x0FFF|\\d+)"
        ]

        // 4. 执行精准替换（保留原始格式）
        for (paramName, value) in parameters {
            let pattern = "var \(paramName) = \(paramReplacements[paramName] ?? "");"
            let replacement = "var \(paramName) = \(value);"
            guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else { continue }
            _ = regex.replaceMatches(in: mutableContent,
                                     options: [],
                                     range: NSRange(location: 0, length: mutableContent.length),
                                     withTemplate: replacement)
        }

        // 5. 添加生成标记
        mutableContent.insert("// Config generated on \(Date())\n", at: 0)

        return mutableContent as String
    }

    // MARK: - 文件操作

    private func saveConfigTXT(_ content: String) -> String {
        let fileName = "LW003-PLUS decoder.txt"
        let documentPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).last ?? ""
        let filePath = (documentPath as NSString).appendingPathComponent(fileName)

        try? content.write(toFile: filePath, atomically: true, encoding: .utf8)

        return filePath
    }

    // MARK: - 邮件发送

    private func sendConfigFileByEmail(_ filePath: String) {
        guard MFMailComposeViewController.canSendMail() else {
            //如果是未绑定有效的邮箱，则跳转到系统自带的邮箱去处理
            if let url = URL(string: "MESSAGE://") {
                UIApplication.shared.open(url, options: [:], completionHandler: nil)
            }
            return
        }

        let mailer = MFMailComposeViewController()
        mailer.mailComposeDelegate = self
        mailer.setSubject("LW003-PLUS-decoder")
        mailer.setMessageBody("LW003-PLUS decoder", isHTML: false)
        mailer.addAttachmentData(FileManager.default.contents(atPath: filePath) ?? Data(),
                                 mimeType: "text/plain",
                                 fileName: (filePath as NSString).lastPathComponent)

        present(mailer, animated: true, completion: nil)
    }

    private func loadJsPath() -> String? {
        let jsName = "LW003_PLUS"
        let jsExt = "js"

        // SPM 自动生成资源 bundle 的命名格式为 <Target>_<Module>.bundle，
        // 例如 MKLoRaWAN-AI_MKLoRaWAN-AI.bundle；旧工程可能是 MKLoRaWAN-AI.bundle。
        let bundleNames = [
            "MKLoRaWAN-AI_MKLoRaWAN-AI",
            "MKLoRaWAN-AI",
        ]
        let candidates: [Bundle?] = [
            Bundle.main,
            Bundle(for: MKAISwiftDeviceInfoController.self),
            MKAISwiftResource.bundle,
        ]
        for case let bundle? in candidates {
            // 1. 尝试直接在该 bundle 里找 JS
            if let direct = bundle.path(forResource: jsName, ofType: jsExt), MKValid.isStringValid(direct) {
                return direct
            }
            // 2. 尝试在该 bundle 里找各命名的 .bundle 再取 JS
            for bundleName in bundleNames {
                guard let bundlePath = bundle.path(forResource: bundleName, ofType: "bundle"),
                      MKValid.isStringValid(bundlePath) else { continue }
                guard let jsPath = Bundle(path: bundlePath)?.path(forResource: jsName, ofType: jsExt),
                      MKValid.isStringValid(jsPath) else { continue }
                return jsPath
            }
        }
        print("[MKAISwiftDeviceInfoController] \(jsName).\(jsExt) not found in any candidate bundle")
        return nil
    }

    // MARK: - UI

    private func loadSubViews() {
        defaultTitle = "Device Information"
        view.addSubview(tableView)
        tableView.snp.makeConstraints { make in
            make.left.right.equalTo(0)
            make.top.equalTo(view).offset(MKLayout.topBarHeight)
            make.bottom.equalTo(view).offset(-MKLayout.safeAreaBottom)
        }
    }
}

// MARK: - MFMailComposeViewControllerDelegate
extension MKAISwiftDeviceInfoController: MFMailComposeViewControllerDelegate {

    public func mailComposeController(_ controller: MFMailComposeViewController,
                                      didFinishWith result: MFMailComposeResult,
                                      error: Error?) {
        switch result {
        case .cancelled:  //取消
            break
        case .saved:      //用户保存
            break
        case .sent:       //用户点击发送
            view.showCentralToast("send success")
        case .failed: //用户尝试保存或发送邮件失败
            break
        @unknown default:
            break
        }
        dismiss(animated: true, completion: nil)
    }
}

// MARK: - UITableViewDelegate
extension MKAISwiftDeviceInfoController: UITableViewDelegate {

    public func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        44
    }

    public func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        // section0 / section3 / section4 / section5 / section6 有 header
        if section == 0 || section == 3 || section == 4 || section == 5 || section == 6 || section == 7 {
            return 10
        }
        return 0
    }

    public func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = MKSwiftTableSectionLineHeader.dequeueHeader(with: tableView)
        if section < headerList.count {
            headerView.headerModel = headerList[section]
        }
        return headerView
    }

    public func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 1 && indexPath.row == 0 {
            //DFU
            let vc = MKLoRaSwiftUpdateController()
            vc.pageProtocol = MKAISwiftUpdateModel()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 5 && indexPath.row == 0 {
            //Battery Consumption Information
            let vc = MKAISwiftBatteryConsumptionController()
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 6 && indexPath.row == 0 {
            //Debugger Mode
            let vc = MKLoRaSwiftDebuggerController()
            let debuggerModel = MKAISwiftDebuggerModel()
            debuggerModel.macAddress = dataModel.macAddress
            vc.pageProtocol = debuggerModel
            navigationController?.pushViewController(vc, animated: true)
            return
        }
        if indexPath.section == 7 && indexPath.row == 0 {
            //Decoder Export
            exportDecoder()
            return
        }
    }
}

// MARK: - UITableViewDataSource
extension MKAISwiftDeviceInfoController: UITableViewDataSource {

    public func numberOfSections(in tableView: UITableView) -> Int {
        7 + (dataModel.supportDecoderExport ? 1 : 0)
    }

    public func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 { return section0List.count }
        if section == 1 { return section1List.count }
        if section == 2 { return section2List.count }
        if section == 3 { return section3List.count }
        if section == 4 { return section4List.count }
        if section == 5 { return section5List.count }
        if section == 6 { return section6List.count }
        if section == 7 { return section7List.count }
        return 0
    }

    public func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 1 {
            // Firmware Version，右侧带DFU按钮
            let dfuCell = MKSwiftDeviceInfoDfuCell.initCellWithTableView(tableView)
            dfuCell.dataModel = section1List[indexPath.row]
            dfuCell.delegate = self
            return dfuCell
        }
        let cell = MKSwiftNormalTextCell.initCellWithTableView(tableView)
        if indexPath.section == 0 {
            cell.dataModel = section0List[indexPath.row]
        } else if indexPath.section == 2 {
            cell.dataModel = section2List[indexPath.row]
        } else if indexPath.section == 3 {
            cell.dataModel = section3List[indexPath.row]
        } else if indexPath.section == 4 {
            cell.dataModel = section4List[indexPath.row]
        } else if indexPath.section == 5 {
            cell.dataModel = section5List[indexPath.row]
        } else if indexPath.section == 6 {
            cell.dataModel = section6List[indexPath.row]
        } else if indexPath.section == 7 {
            cell.dataModel = section7List[indexPath.row]
        }
        return cell
    }
}

// MARK: - MKSwiftDeviceInfoDfuCellDelegate
/// 用户点击了右侧DFU按钮
extension MKAISwiftDeviceInfoController: MKSwiftDeviceInfoDfuCellDelegate {

    /// - Parameter index: cell所在序列号
    public func mk_textButtonCell_buttonAction(_ index: Int) {
        if index == 0 {
            // DFU
            let vc = MKLoRaSwiftUpdateController()
            vc.pageProtocol = MKAISwiftUpdateModel()
            navigationController?.pushViewController(vc, animated: true)
        }
    }
}
