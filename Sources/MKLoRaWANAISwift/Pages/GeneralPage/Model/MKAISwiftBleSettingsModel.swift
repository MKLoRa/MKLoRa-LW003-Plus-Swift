//
//  MKAISwiftBleSettingsModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKSwiftCustomUI
import MKLoRaSwiftCommonModule

public class MKAISwiftBleSettingsModel: NSObject, MKLoRaSwiftBleSettingsPageProtocol {

    /// ADV Name
    public var advName: String = ""

    /*
     0,   //RadioTxPower:-40dBm
     1,   //-20dBm
     2,   //-16dBm
     3,   //-12dBm
     4,    //-8dBm
     5,    //-4dBm
     6,       //0dBm
     7,     //2dBm
     8,       //3dBm
     9,       //4dBm
     10,      //5dBm
     11,     //6dBm
     12,     //7dBm
     13,     //8dBm

     */
    public var txPower: Int = 0

    /// ADV Interval（对应 OC `advInterval`）
    public var interval: String = ""

    /// Beacon Mode
    public var beaconMode: Bool = false

    /// Broadcast Timeout
    public var timeout: String = ""

    /// Login Password
    public var needPassword: Bool = false

    /// Change Password 弹窗所需的控制器（weak 持有）
    public weak var settingsController: UIViewController?

    private let readQueue = DispatchQueue(label: "BleSettingsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    private var passwordAsciiStr: String = ""

    private var confirmAsciiStr: String = ""

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readAdvName() {
                self.operationFailedBlock(with: "Read Device Name Error", block: failedBlock)
                return
            }
            if !self.readAdvInterval() {
                self.operationFailedBlock(with: "Read Adv Interval Error", block: failedBlock)
                return
            }
            if !self.readBeaconMode() {
                self.operationFailedBlock(with: "Read Beacon Mode Error", block: failedBlock)
                return
            }
            if !self.readBroadcastTimeout() {
                self.operationFailedBlock(with: "Read Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.readNeedPassword() {
                self.operationFailedBlock(with: "Read Need Password Error", block: failedBlock)
                return
            }
            if !self.readTxPower() {
                self.operationFailedBlock(with: "Read Tx Power Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.validParams() {
                self.operationFailedBlock(with: "Opps！Save failed. Please check the input characters and try again.",
                                          block: failedBlock)
                return
            }
            if !self.configAdvName() {
                self.operationFailedBlock(with: "Config Device Name Error", block: failedBlock)
                return
            }
            if !self.configAdvInterval() {
                self.operationFailedBlock(with: "Config Adv Interval Error", block: failedBlock)
                return
            }
            if !self.configBeaconMode() {
                self.operationFailedBlock(with: "Config Beacon Mode Error", block: failedBlock)
                return
            }
            if !self.configBroadcastTimeout() {
                self.operationFailedBlock(with: "Config Broadcast Timeout Error", block: failedBlock)
                return
            }
            if !self.configTxPower() {
                self.operationFailedBlock(with: "Config Tx Power Error", block: failedBlock)
                return
            }
            //最新固件，蓝牙密码开关由关变为开时，蓝牙会自动断开连接，所以最后一条数据发送这个
            if !self.configNeedPassword() {
                self.operationFailedBlock(with: "Config Need Password Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - MKLoRaSwiftBleSettingsPageProtocol optional

    public var hasLoginPassword: Bool {
        MKAISwiftConnectModel.shared.hasPassword
    }

    public func bleSettingsPageTxPowerValues() -> [String] {
        ["-40dBm", "-20dBm", "-16dBm", "-12dBm", "-8dBm", "-4dBm", "0dBm",
         "2dBm", "3dBm", "4dBm", "5dBm", "6dBm", "7dBm", "8dBm"]
    }

    public var bleSettingsPageAdvNameMaxLength: Int {
        20
    }

    public var bleSettingsPageAlwaysShowBroadcastTimeout: Bool {
        true
    }

    public func bleSettingsPageTitle() -> String? {
        "Bluetooth Broadcast Settings"
    }

    public func bleSettingsPageSaveIcon() -> UIImage? {
        MKAISwiftResource.icon(name: "ai_slotSaveIcon")
    }

    public func bleSettingsPageNavTitleFont() -> UIFont? {
        MKFont.font(13)
    }

    public func bleSettingsPageDidSelectChangePassword() {
        configPassword()
    }

    // MARK: - 设置密码

    private func configPassword() {
        let cancelAction = MKSwiftAlertViewAction(title: "Cancel", handler: {
        })

        let confirmAction = MKSwiftAlertViewAction(title: "OK", handler: { [weak self] in
            Task { @MainActor in
                self?.setPasswordToDevice()
            }
        })
        let passwordField = MKSwiftAlertViewTextField(textValue: "",
                                                      placeholder: "Enter new password",
                                                      textFieldType: .normal,
                                                      maxLength: 8,
                                                      handler: { [weak self] text in
                                                          guard let self = self else { return }
                                                          self.passwordAsciiStr = text
                                                      })

        let confirmField = MKSwiftAlertViewTextField(textValue: "",
                                                     placeholder: "Enter new password again",
                                                     textFieldType: .normal,
                                                     maxLength: 8,
                                                     handler: { [weak self] text in
                                                         guard let self = self else { return }
                                                         self.confirmAsciiStr = text
                                                     })

        let msg = "Note:The password should be 8 characters."
        let alertView = MKSwiftAlertView()
        alertView.addAction(cancelAction)
        alertView.addAction(confirmAction)
        alertView.addTextField(passwordField)
        alertView.addTextField(confirmField)
        alertView.showAlert(title: "Change Password",
                            message: msg,
                            notificationName: Notification.Name.mk_ai_needDismissAlert.rawValue)
    }

    @MainActor
    private func setPasswordToDevice() {
        let password = passwordAsciiStr
        let confirmpassword = confirmAsciiStr
        guard let settingView = settingsController?.view else { return }
        if !MKValid.isStringValid(password)
            || !MKValid.isStringValid(confirmpassword)
            || password.count != 8
            || confirmpassword.count != 8 {
            settingView.showCentralToast("The password should be 8 characters.Please try again.")
            return
        }
        if password != confirmpassword {
            settingView.showCentralToast("Password do not match! Please try again.")
            return
        }
        MKSwiftHudManager.shared.showHUD(with: "Setting...", in: settingView, isPenetration: false)
        MKAISwiftInterface.ai_configPassword(password, sucBlock: { [weak self] in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast("Success")
        }, failedBlock: { [weak self] error in
            MKSwiftHudManager.shared.hide()
            guard let self = self else { return }
            self.settingsController?.view.showCentralToast((error as NSError).userInfo["errorInfo"] as? String ?? "")
        })
    }

    // MARK: - interface

    private func readAdvName() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readDeviceName(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.advName = result?["deviceName"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvName() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDeviceName(advName, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAdvInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readAdvInterval(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.interval = result?["interval"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAdvInterval() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configAdvInterval(Int(interval) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBroadcastTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBroadcastTimeout(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.timeout = result?["timeout"] as? String ?? ""
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBroadcastTimeout() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBroadcastTimeout(Int(timeout) ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readBeaconMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readBeaconStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.beaconMode = result?["isOn"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configBeaconMode() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configBeaconStatus(beaconMode, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNeedPassword() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readConnectationNeedPassword(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.needPassword = result?["need"] as? Bool ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNeedPassword() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configNeedPassword(needPassword, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readTxPower() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readTxPower(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.txPower = self.fetchTxPowerValue(result?["txPower"] as? String ?? "")
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configTxPower() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configTxPower(MKAISwiftTxPower(rawValue: txPower) ?? .neg4dBm, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })

        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlock(with msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "BleSettingsParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func validParams() -> Bool {
        if advName.count > 20 {
            return false
        }
        guard MKValid.isStringValid(timeout),
              let timeoutValue = Int(timeout),
              timeoutValue >= 1,
              timeoutValue <= 60 else {
            return false
        }
        guard MKValid.isStringValid(interval),
              let intervalValue = Int(interval),
              intervalValue >= 1,
              intervalValue <= 100 else {
            return false
        }
        return true
    }

    private func fetchTxPowerValue(_ txPower: String) -> Int {
        switch txPower {
        case "-40dBm": return 0
        case "-20dBm": return 1
        case "-16dBm": return 2
        case "-12dBm": return 3
        case "-8dBm": return 4
        case "-4dBm": return 5
        case "0dBm": return 6
        case "2dBm": return 7
        case "3dBm": return 8
        case "4dBm": return 9
        case "5dBm": return 10
        case "6dBm": return 11
        case "7dBm": return 12
        case "8dBm": return 13
        default: return 5
        }
    }
}
