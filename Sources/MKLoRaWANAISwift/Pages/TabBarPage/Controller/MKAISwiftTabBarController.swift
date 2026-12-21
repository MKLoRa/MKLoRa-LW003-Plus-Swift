//
//  MKAISwiftTabBarController.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

// MARK: - Delegate

/// 对应 OC `MKAITabBarControllerDelegate`
public protocol MKAISwiftTabBarControllerDelegate: UITabBarControllerDelegate {

    /// 返回到扫描页面，肯定需要开启扫描，当 dfu 升级之后返回扫描页面，则需要重新设置扫描代理
    /// - Parameter need: true:DFU 升级情况下返回，需要设置扫描代理；false: 不需要重设代理
    func mk_ai_needResetScanDelegate(_ need: Bool)
}

// MARK: - TabBarController

/// TabBar 页面（对应 OC `MKAITabBarController`）。
///
/// OC 用 `@dynamic delegate` 把 `delegate` 重声明为 `MKAITabBarControllerDelegate`，
/// Swift 不允许用不同的协议类型覆盖 `UITabBarController.delegate`，
/// 因此业务代理命名为 `afDelegate`，用法为 `tabBarController.afDelegate = self`。
public class MKAISwiftTabBarController: UITabBarController {

    /// 业务代理（替代 OC 中被重声明的 `delegate`）
    public weak var afDelegate: MKAISwiftTabBarControllerDelegate?

    /// 当触发
    /// 01:表示连接成功后，1分钟内没有通过密码验证（未输入密码，或者连续输入密码错误）认为超时，返回结果， 然后断开连接
    /// 02:修改密码成功后，返回结果，断开连接
    /// 03:连续三分钟设备没有数据通信断开，返回结果，断开连接
    /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
    /// 05:设备恢复出厂设置
    private var disconnectType = false

    /// 产品要求，进入debugger模式之后，设备断开连接也要停留在当前页面，只有退出debugger模式才进行正常模式通信
    private var isDebugger = false

    deinit {
        NotificationCenter.default.removeObserver(self)
    }

    public override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        let contained = navigationController?.viewControllers.contains(self) ?? false
        if !contained {
            MKAISwiftCentralManager.shared.disconnect()
        }
    }

    public override func viewDidLoad() {
        super.viewDidLoad()
        loadSubPages()
        addNotifications()
    }

    // MARK: - Notification

    private func addNotifications() {
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(gotoScanPage),
                                              name: .mk_ai_popToRootViewControllerNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(dfuUpdateComplete),
                                              name: .mk_ai_centralDeallocNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(centralManagerStateChanged),
                                              name: .mk_ai_centralManagerStateChangedNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(disconnectTypeNotification(_:)),
                                              name: .mk_ai_deviceDisconnectTypeNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceConnectStateChanged),
                                              name: .mk_ai_peripheralConnectStateChangedNotification,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceEnterDebuggerMode),
                                              name: .mk_ai_startDebuggerMode,
                                              object: nil)
        NotificationCenter.default.addObserver(self,
                                              selector: #selector(deviceStopDebuggerMode),
                                              name: .mk_ai_stopDebuggerMode,
                                              object: nil)
    }

    // MARK: - notes

    @objc private func gotoScanPage() {
        dismiss(animated: true) { [weak self] in
            self?.afDelegate?.mk_ai_needResetScanDelegate(false)
        }
    }

    @objc private func dfuUpdateComplete() {
        dismiss(animated: true) { [weak self] in
            self?.afDelegate?.mk_ai_needResetScanDelegate(true)
        }
    }

    @objc private func disconnectTypeNotification(_ note: Notification) {
        let type = note.userInfo?["type"] as? String ?? ""
        /// 02:修改密码成功后，返回结果，断开连接
        /// 03:连续三分钟设备没有数据通信断开，返回结果，断开连接
        /// 04:重启设备，就不需要显示断开连接的弹窗了，只需要显示对应的弹窗
        /// 05:设备恢复出厂设置
        disconnectType = true
        if type == "02" {
            showAlertWithMsg("Password changed successfully! Please reconnect the device.", title: "Change Password")
            return
        }
        if type == "03" {
            showAlertWithMsg("No data communication for 3 minutes, the device is disconnected.", title: "")
            return
        }
        if type == "04" {
            showAlertWithMsg("Reboot successfully!Please reconnect the device.", title: "Dismiss")
            return
        }
        if type == "05" {
            showAlertWithMsg("Factory reset successfully!Please reconnect the device.", title: "Factory Reset")
            return
        }
        // 异常断开
        let msg = "Device disconnected for unknown reason.(\(type))"
        showAlertWithMsg(msg, title: "Dismiss")
    }

    @objc private func centralManagerStateChanged() {
        if disconnectType {
            return
        }
        if MKAISwiftCentralManager.shared.centralStatus() != .enable {
            showAlertWithMsg("The current system of bluetooth is not available!", title: "Dismiss")
        }
    }

    @objc private func deviceConnectStateChanged() {
        if disconnectType {
            return
        }
        showAlertWithMsg("The device is disconnected.", title: "Dismiss")
    }

    @objc private func deviceEnterDebuggerMode() {
        isDebugger = true
    }

    @objc private func deviceStopDebuggerMode() {
        isDebugger = false
    }

    // MARK: - private method

    private func showAlertWithMsg(_ msg: String, title: String) {
        // 让setting页面推出的alert消失
        NotificationCenter.default.post(name: .mk_ai_needDismissAlert, object: nil)
        // 让所有MKPickView消失
        NotificationCenter.default.post(name: Notification.Name("mk_customUIModule_dismissPickView"), object: nil)

        let confirmAction = MKSwiftAlertViewAction(title: "OK") { [weak self] in
            guard let self = self else { return }
            if !self.isDebugger {
                self.gotoScanPage()
            }
        }
        let alertView = MKSwiftAlertView()
        alertView.addAction(confirmAction)
        alertView.showAlert(title: title,
                            message: msg,
                            notificationName: "mk_ai_needDismissAlert")
    }

    private func loadSubPages() {
        // LORA 页面
        let loraPage = MKLoRaSwiftController()
        loraPage.pageProtocol = MKAISwiftLoRaPageModel()
        loraPage.tabBarItem.title = "LORA"
        loraPage.tabBarItem.image = MKAISwiftResource.icon(name: "ai_lora_tabBarUnselected")
        loraPage.tabBarItem.selectedImage = MKAISwiftResource.icon(name: "ai_lora_tabBarSelected")
        let advNav = MKSwiftBaseNavigationController(rootViewController: loraPage)

        // SCANNER 页面
        let scannerPage = MKAISwiftBleGatewayController()
        scannerPage.tabBarItem.title = "SCANNER"
        scannerPage.tabBarItem.image = MKAISwiftResource.icon(name: "ai_scanner_tabBarUnselected")
        scannerPage.tabBarItem.selectedImage = MKAISwiftResource.icon(name: "ai_scanner_tabBarSelected")
        let scannerNav = MKSwiftBaseNavigationController(rootViewController: scannerPage)

        // GENERAL 页面
        let settingPage = MKAISwiftGeneralController()
        settingPage.tabBarItem.title = "GENERAL"
        settingPage.tabBarItem.image = MKAISwiftResource.icon(name: "ai_setting_tabBarUnselected")
        settingPage.tabBarItem.selectedImage = MKAISwiftResource.icon(name: "ai_setting_tabBarSelected")
        let settingNav = MKSwiftBaseNavigationController(rootViewController: settingPage)

        // DEVICE 页面
        let deviceInfo = MKAISwiftDeviceSettingController()
        deviceInfo.tabBarItem.title = "DEVICE"
        deviceInfo.tabBarItem.image = MKAISwiftResource.icon(name: "ai_device_tabBarUnselected")
        deviceInfo.tabBarItem.selectedImage = MKAISwiftResource.icon(name: "ai_device_tabBarSelected")
        let deviceInfoPage = MKSwiftBaseNavigationController(rootViewController: deviceInfo)

        viewControllers = [advNav, scannerNav, settingNav, deviceInfoPage]
    }
}
