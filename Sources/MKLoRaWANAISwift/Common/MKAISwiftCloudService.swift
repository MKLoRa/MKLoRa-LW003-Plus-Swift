//
//  MKAISwiftCloudService.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/18.
//

import UIKit

/// MOKO IoT DM 云端能力协议。
///
/// OC 版本直接依赖 `MKIoTDM_iOS`（登录、退出、创建设备接口）。
/// Swift 版本将该依赖抽象为协议，由宿主 App（或后续的 Swift 版 IoT DM 模块）注入实现。
/// 未注入实现时，页面按「未登录」状态展示，创建设备会返回失败。
public protocol MKAISwiftCloudServiceProtocol: AnyObject {

    /// 当前登录账号
    var account: String { get }

    /// 是否已登录
    var isLoggedIn: Bool { get }

    /// 弹出登录流程
    func showLogin(from viewController: UIViewController, completion: @escaping () -> Void)

    /// 弹出退出登录确认
    func showLogout(from viewController: UIViewController, completion: @escaping () -> Void)

    /// 将设备添加到云端
    /// - Parameters:
    ///   - params: 请求参数（见 `MKAISwiftCreateLoRaDeviceModel.params()`）
    ///   - sucBlock: 成功回调
    ///   - failedBlock: 失败回调
    func addLoRaDevice(params: [String: Any],
                       sucBlock: @escaping () -> Void,
                       failedBlock: @escaping (NSError) -> Void)
}

/// 云端能力注入点
public final class MKAISwiftCloudService {

    public static let shared = MKAISwiftCloudService()

    public weak var service: MKAISwiftCloudServiceProtocol?

    private init() {}
}
