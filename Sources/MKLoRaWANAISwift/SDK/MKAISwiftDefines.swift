//
//  MKAISwiftDefines.swift
//  MKLoRaWANAISwiftSDK
//
//  Created by aa on 2026/12/18.
//

import Foundation

// MARK: - 通知名

public extension Notification.Name {

    /// 设备连接状态变化通知
    static let mk_ai_peripheralConnectStateChangedNotification =
        Notification.Name("mk_ai_peripheralConnectStateChangedNotification")

    /// 蓝牙中心状态变化通知
    static let mk_ai_centralManagerStateChangedNotification =
        Notification.Name("mk_ai_centralManagerStateChangedNotification")

    /// 设备断开连接的类型通知
    static let mk_ai_deviceDisconnectTypeNotification =
        Notification.Name("mk_ai_deviceDisconnectTypeNotification")
}

// MARK: - MKAICentralManager

/// 设备连接状态（对应 OC `mk_ai_centralConnectStatus`）
public enum MKAISwiftCentralConnectStatus: Int, Sendable {
    /// 未知状态
    case unknow = 0
    /// 正在连接
    case connecting
    /// 连接成功
    case connected
    /// 连接失败
    case connectedFailed
    case disconnect
}

/// 蓝牙中心状态（对应 OC `mk_ai_centralManagerStatus`）
public enum MKAISwiftCentralManagerStatus: Int, Sendable {
    /// 不可用
    case unable = 0
    /// 可用状态
    case enable
}

/// GPS 定位策略（对应 OC `mk_ai_gpsFixStrategy`）
public enum MKAISwiftGPSFixStrategy: Int, Sendable {
    /// No Report
    case noReport = 0
    /// Periodic Report
    case periodic
    /// Timing Report
    case timing
    /// Motion Report
    case motion
    /// Report With Ble Payload
    case reportWithBlePayload
}

/// 低电提示百分比（对应 OC `mk_ai_lowPowerPrompt`）
public enum MKAISwiftLowPowerPrompt: Int, Sendable {
    case tenPercent = 0
    case twentyPercent
    case thirtyPercent
    case fortyPercent
    case fiftyPercent
}

/// 运动检测状态（对应 OC `mk_ai_detectionStatus`）
public enum MKAISwiftDetectionStatus: Int, Sendable {
    case noMotionDetected = 0
    case motionDetected
    case all
}

/// 传感器灵敏度（对应 OC `mk_ai_sensorSensitivity`）
public enum MKAISwiftSensorSensitivity: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// 门磁状态（对应 OC `mk_ai_doorStatus`）
public enum MKAISwiftDoorStatus: Int, Sendable {
    case close = 0
    case open
    case all
}

/// 延迟响应状态（对应 OC `mk_ai_delayResponseStatus`）
public enum MKAISwiftDelayResponseStatus: Int, Sendable {
    case low = 0
    case medium
    case high
    case all
}

/// LoRaWAN 频段（对应 OC `mk_ai_loraWanRegion`）
public enum MKAISwiftLoRaWANRegion: Int, Sendable {
    case as923 = 0
    case au915
    case eu868
    case kr920
    case in865
    case us915
    case ru864
    case as923_1
    case as923_2
    case as923_3
    case as923_4
}

/// LoRaWAN 入网方式（对应 OC `mk_ai_loraWanModem`）
public enum MKAISwiftLoRaWANModem: Int, Sendable {
    case abp = 0
    case otaa
}

/// LoRaWAN Class 类型（对应 OC `mk_ai_loraWanClassType`）
public enum MKAISwiftLoRaWANClassType: Int, Sendable {
    /// Class A.
    case classA = 0
    /// Class C.
    case classC
}

/// LoRaWAN 消息类型（对应 OC `mk_ai_messageType`）
public enum MKAISwiftMessageType: Int, Sendable {
    /// Unconfirmed.
    case unconfirmed = 0
    /// Confirmed.
    case confirmed
}

/// 数据保留策略（对应 OC `mk_ai_dataRetentionStrategy`）
public enum MKAISwiftDataRetentionStrategy: Int, Sendable {
    /// Current Cycle Priority.
    case currentCyclePriority = 0
    /// Next Cycle Priority.
    case nextCyclePriority
}

/// 上报数据最大长度（对应 OC `mk_ai_reportDataMaxLengthType`）
public enum MKAISwiftReportDataMaxLengthType: Int, Sendable {
    /// Level 1(115 Bytes).
    case level1 = 0
    /// Level 2(242 Bytes).
    case level2
}

/// 扫描上报策略（对应 OC `mk_ai_scanReportStrategy`）
public enum MKAISwiftScanReportStrategy: Int, Sendable {
    /// No Scan & No Report
    case close = 0
    /// Timing Scan & Immediately Report
    case timingScanImmediatelyReport
    /// Periodic Scan & Immediately Report
    case periodicScanImmediatelyReport
    /// Scan Always On & Periodic Report
    case scanAlwaysOnPeriodicReport
    /// Periodic Scan & Periodic Report
    case periodicScanPeriodicReport
    /// Scan Always On & Timing Report
    case scanAlwaysOnTimingReport
    /// Timing Scan & Timing Report
    case timingScanTimingReport
    /// Periodic Scan & Timing Report
    case periodicScanTimingReport
}

/// 按其他条件过滤（对应 OC `mk_ai_filterByOther`）
public enum MKAISwiftFilterByOther: Int, Sendable {
    /// Filter by A condition.
    case a = 0
    /// Filter by A & B condition.
    case ab
    /// Filter by A | B condition.
    case aOrB
    /// Filter by A & B & C condition.
    case abc
    /// Filter by (A & B) | C condition.
    case abOrC
    /// Filter by A | B | C condition.
    case aOrBOrC
}

/// 磁铁开机方式（对应 OC `mk_ai_magnetTurnOnMethod`）
public enum MKAISwiftMagnetTurnOnMethod: Int, Sendable {
    /// Multiple approaches
    case multipleApproaches = 0
    /// Continuous approach
    case continuousApproach
}

/// 蓝牙发射功率（对应 OC `mk_ai_txPower`）
public enum MKAISwiftTxPower: Int, Sendable {
    /// RadioTxPower:-40dBm
    case neg40dBm = 0
    /// -20dBm
    case neg20dBm
    /// -16dBm
    case neg16dBm
    /// -12dBm
    case neg12dBm
    /// -8dBm
    case neg8dBm
    /// -4dBm
    case neg4dBm
    /// 0dBm
    case zero0dBm
    /// 2dBm
    case two2dBm
    /// 3dBm
    case three3dBm
    /// 4dBm
    case four4dBm
    /// 5dBm
    case five5dBm
    /// 6dBm
    case six6dBm
    /// 7dBm
    case seven7dBm
    /// 8dBm
    case eight8dBm
}

/// 重复数据过滤（对应 OC `mk_ai_duplicateDataFilter`）
public enum MKAISwiftDuplicateDataFilter: Int, Sendable {
    /// None
    case none = 0
    /// MAC
    case mac
    /// MAC+Data Type
    case macAndDataType
    /// MAC+Raw Data
    case macAndRawData
}

/// PHY 模式（对应 OC `mk_ai_PHYMode`）
public enum MKAISwiftPHYMode: Int, Sendable {
    /// 1M PHY (BLE 4.x)
    case ble4 = 0
    /// 1M PHY (BLE 5)
    case ble5
    /// 1M PHY (BLE 4.x + BLE 5)
    case ble4AndBle5
    /// Coded PHY(BLE 5)
    case codedBle5
}

/// 过滤条件之间的关系（对应 OC `mk_ai_filterRelationship`）
public enum MKAISwiftFilterRelationship: Int, Sendable {
    case null = 0
    case mac
    case advName
    case rawData
    case advNameAndRawData
    case macAndAdvNameAndRawData
    case advNameOrRawData
}

/// 按 TLM 版本过滤（对应 OC `mk_ai_filterByTLMVersion`）
public enum MKAISwiftFilterByTLMVersion: Int, Sendable {
    /// Do not filter data.
    case null = 0
    /// Unencrypted TLM data.
    case version0
    /// Encrypted TLM data.
    case version1
}

/// NanoBeacon 广播类型（对应 OC `mk_ai_nanoBeaconAdvType`）
public enum MKAISwiftNanoBeaconAdvType: Int, Sendable {
    case all = 0
    case norma
    case trigger
}

/// NanoBeacon 触发状态（对应 OC `mk_ai_nanoBeaconTriggerStatus`）
public enum MKAISwiftNanoBeaconTriggerStatus: Int, Sendable {
    case all = 0
    case no
    case cutOff
    case button
    case btnAndCutOff
}

// MARK: - 类型别名（保持 OC 前缀大写写法，便于与接口层一致）

public typealias MKAISwiftGpsFixStrategy = MKAISwiftGPSFixStrategy

public typealias MKAISwiftBXPACCContentProtocol = MKAISwiftBxpACCContentProtocol

public typealias MKAISwiftBXPTHContentProtocol = MKAISwiftBxpTHContentProtocol

public typealias MKAISwiftBXPDeviceInfoContentProtocol = MKAISwiftBxpDeviceInfoContentProtocol

public typealias MKAISwiftBXPTagContentProtocol = MKAISwiftBxpTagContentProtocol

public typealias MKAISwiftBXPTofContentProtocol = MKAISwiftBxpTofContentProtocol

public typealias MKAISwiftBXPPirContentProtocol = MKAISwiftBxpPirContentProtocol

public typealias MKAISwiftBXPBeaconContentProtocol = MKAISwiftBxpBeaconContentProtocol

public typealias MKAISwiftBXPButtonContentProtocol = MKAISwiftBxpButtonContentProtocol

// MARK: - 协议

/// 扫描时间点（对应 OC `mk_ai_scanTimePointProtocol`）
public protocol MKAISwiftScanTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0:00   1:10   2:20   3:30    4:40   5:50
    var minuteGear: Int { get set }
}

/// 定时模式上报时间点（对应 OC `mk_ai_timingModeReportingTimePointProtocol`）
public protocol MKAISwiftTimingModeReportingTimePointProtocol: AnyObject {
    /// 0~23
    var hour: Int { get set }
    /// 0-59
    var minuteGear: Int { get set }
}

/// 运动模式事件（对应 OC `mk_ai_motionModeEventsProtocol`）
public protocol MKAISwiftMotionModeEventsProtocol: AnyObject {
    var notifyEventOnStart: Bool { get set }
    var fixOnStart: Bool { get set }
    var notifyEventInTrip: Bool { get set }
    var fixInTrip: Bool { get set }
    var notifyEventOnEnd: Bool { get set }
    var fixOnEnd: Bool { get set }
}

/// BLE 过滤原始数据（对应 OC `mk_ai_BLEFilterRawDataProtocol`）
public protocol MKAISwiftBLEFilterRawDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.
    var minIndex: Int { get set }
    /// Data location to end filtering.
    var maxIndex: Int { get set }
    /// The currently filtered content. If minIndex==0,maxIndex must be 0.The data length should be
    /// maxIndex-minIndex, if maxIndex=0&&minIndex==0, the item length is not checked whether it meets the
    /// requirements.MAX length:29 Bytes
    var rawData: String { get set }
}

// MARK: - ***********************Content Protocol************************

/// 基础广播内容（对应 OC `mk_ai_baseContentProtocol`）
public protocol MKAISwiftBaseContentProtocol: AnyObject {
    /// YES:Report.     NO:Not Reported.
    var macAddress: Bool { get set }
    var rssi: Bool { get set }
    var timestamp: Bool { get set }
    var advertising: Bool { get set }
    var response: Bool { get set }
}

/// iBeacon 广播内容（对应 OC `mk_ai_beaconContentProtocol`）
public protocol MKAISwiftBeaconContentProtocol: MKAISwiftBaseContentProtocol {
    var uuid: Bool { get set }
    var major: Bool { get set }
    var minor: Bool { get set }
    /// Measured RSSI@1M
    var measured: Bool { get set }
}

/// UID 广播内容（对应 OC `mk_ai_uidContentProtocol`）
public protocol MKAISwiftUIDContentProtocol: MKAISwiftBaseContentProtocol {
    /// RSSI@0M
    var measured: Bool { get set }
    var namespaceID: Bool { get set }
    var instanceID: Bool { get set }
}

/// URL 广播内容（对应 OC `mk_ai_urlContentProtocol`）
public protocol MKAISwiftURLContentProtocol: MKAISwiftBaseContentProtocol {
    /// RSSI@0M
    var measured: Bool { get set }
    var url: Bool { get set }
}

/// TLM 广播内容（对应 OC `mk_ai_tlmContentProtocol`）
public protocol MKAISwiftTLMContentProtocol: MKAISwiftBaseContentProtocol {
    var version: Bool { get set }
    var battery: Bool { get set }
    var temperature: Bool { get set }
    /// 对应 OC `ADV_CNT`
    var advCnt: Bool { get set }
    /// 对应 OC `SEC_CNT`
    var secCnt: Bool { get set }
}

/// BXP Beacon 广播内容（对应 OC `mk_ai_bxpBeaconContentProtocol`）
public protocol MKAISwiftBxpBeaconContentProtocol: MKAISwiftBeaconContentProtocol {
    var txPower: Bool { get set }
    var advInterval: Bool { get set }
}

/// BXP DeviceInfo 广播内容（对应 OC `mk_ai_bxpDeviceInfoContentProtocol`）
public protocol MKAISwiftBxpDeviceInfoContentProtocol: MKAISwiftBaseContentProtocol {
    var txPower: Bool { get set }
    var rangingData: Bool { get set }
    var advInterval: Bool { get set }
    var battery: Bool { get set }
    var deviceProperty: Bool { get set }
    var switchStatus: Bool { get set }
    var firmwareVersion: Bool { get set }
    var deviceName: Bool { get set }
}

/// BXP ACC 广播内容（对应 OC `mk_ai_bxpACCContentProtocol`）
public protocol MKAISwiftBxpACCContentProtocol: MKAISwiftBaseContentProtocol {
    var txPower: Bool { get set }
    var rangingData: Bool { get set }
    var advInterval: Bool { get set }
    var sampleRate: Bool { get set }
    var fullScale: Bool { get set }
    var motionThreshold: Bool { get set }
    var axisData: Bool { get set }
    var battery: Bool { get set }
}

/// BXP TH 广播内容（对应 OC `mk_ai_bxpTHContentProtocol`）
public protocol MKAISwiftBxpTHContentProtocol: MKAISwiftBaseContentProtocol {
    var txPower: Bool { get set }
    var rangingData: Bool { get set }
    var advInterval: Bool { get set }
    var temperature: Bool { get set }
    var humidity: Bool { get set }
    var battery: Bool { get set }
}

/// BXP Button 广播内容（对应 OC `mk_ai_bxpButtonContentProtocol`）
public protocol MKAISwiftBxpButtonContentProtocol: MKAISwiftBaseContentProtocol {
    var frameType: Bool { get set }
    var statusFlag: Bool { get set }
    var triggerCount: Bool { get set }
    var deviceID: Bool { get set }
    var firmwareType: Bool { get set }
    var deviceName: Bool { get set }
    var fullScale: Bool { get set }
    var motionThreshold: Bool { get set }
    var axisData: Bool { get set }
    var temperature: Bool { get set }
    var rangingData: Bool { get set }
    var battery: Bool { get set }
    var txPower: Bool { get set }
}

/// NanoBeacon 广播内容（对应 OC `mk_ai_nanoBeaconProtocol`）
public protocol MKAISwiftNanoBeaconProtocol: MKAISwiftBaseContentProtocol {
    var mfgID: Bool { get set }
    var advType: Bool { get set }
    var voltage: Bool { get set }
    var temperature: Bool { get set }
    var secCnt: Bool { get set }
    var triggerStatus: Bool { get set }
}

/// BXP Tag 广播内容（对应 OC `mk_ai_bxpTagContentProtocol`）
public protocol MKAISwiftBxpTagContentProtocol: MKAISwiftBaseContentProtocol {
    var sensorStatus: Bool { get set }
    var hallCount: Bool { get set }
    var motionCount: Bool { get set }
    var axisData: Bool { get set }
    var temperature: Bool { get set }
    var humidity: Bool { get set }
    var battery: Bool { get set }
    var tagID: Bool { get set }
    var deviceName: Bool { get set }
}

/// BXP Tof 广播内容（对应 OC `mk_ai_bxpTofContentProtocol`）
public protocol MKAISwiftBxpTofContentProtocol: MKAISwiftBaseContentProtocol {
    var mfg: Bool { get set }
    var beacon: Bool { get set }
    var battery: Bool { get set }
    var ranging: Bool { get set }
    var user: Bool { get set }
    var subType: Bool { get set }
    var deviceName: Bool { get set }
}

/// BXP PIR 广播内容（对应 OC `mk_ai_bxpPirContentProtocol`）
public protocol MKAISwiftBxpPirContentProtocol: MKAISwiftBaseContentProtocol {
    var pirDelayResponse: Bool { get set }
    var doorStatus: Bool { get set }
    var sensorSensitivity: Bool { get set }
    var sensorDetection: Bool { get set }
    var battery: Bool { get set }
    var major: Bool { get set }
    var minor: Bool { get set }
    var rssi1m: Bool { get set }
    var deviceName: Bool { get set }
}

/// 其他类型数据块配置（对应 OC `mk_ai_otherTypeBlockDataProtocol`）
public protocol MKAISwiftOtherTypeBlockDataProtocol: AnyObject {
    /// The currently filtered data type, refer to the definition of different Bluetooth data types by the
    /// International Bluetooth Organization, 1 byte of hexadecimal data
    var dataType: String { get set }
    /// Data location to start filtering.1~29.
    var minIndex: Int { get set }
    /// Data location to end filtering.minIndex~29.
    var maxIndex: Int { get set }
}

/// 指示灯设置（对应 OC `mk_ai_indicatorSettingsProtocol`）
public protocol MKAISwiftIndicatorSettingsProtocol: AnyObject {
    var lowPower: Bool { get set }
    var charging: Bool { get set }
    var fullCharged: Bool { get set }
    var broadcast: Bool { get set }
    var inFix: Bool { get set }
    var fixSuccess: Bool { get set }
    var fixFailed: Bool { get set }
}

// MARK: - 代理

/// 扫描代理（对应 OC `mk_ai_centralManagerScanDelegate`）
public protocol MKAISwiftCentralManagerScanDelegate: AnyObject {

    /// 扫描到新设备
    ///
    /// ```
    /// [
    ///   "rssi": -40,
    ///   "peripheral": CBPeripheral,
    ///   "deviceName": "设备名称",
    ///   "deviceType": "00",
    ///   "txPower": txPower,
    ///   "battery": "100",
    ///   "voltage": "3.333V",
    ///   "needPassword": true,
    ///   "temperature": "10.05",
    ///   "humidity": "-10.22",
    ///   "macAddress": "AA:BB:CC:DD:EE:FF",
    ///   "connectable": true
    /// ]
    /// ```
    func mk_ai_receiveDevice(_ deviceModel: [String: Any])
}

public extension MKAISwiftCentralManagerScanDelegate {

    /// 开始扫描
    func mk_ai_startScan() {}

    /// 停止扫描
    func mk_ai_stopScan() {}
}

/// 设备存储数据代理（对应 OC `mk_ai_storageDataDelegate`）
public protocol MKAISwiftStorageDataDelegate: AnyObject {
    func mk_ai_receiveStorageData(_ content: String)
}

/// 日志代理（对应 OC `mk_ai_centralManagerLogDelegate`）
public protocol MKAISwiftCentralManagerLogDelegate: AnyObject {
    func mk_ai_receiveLog(_ deviceLog: String)
}

// MARK: - 错误构造

public enum MKAISwiftError {

    /// 中心管理器错误（domain: com.moko.AICentralManager）
    public static func centralManager(_ message: String) -> NSError {
        NSError(domain: "com.moko.AICentralManager",
                code: -999,
                userInfo: ["errorInfo": message])
    }

    /// 通信任务超时错误（domain: com.moko.operationError）
    public static func operation(_ message: String) -> NSError {
        NSError(domain: "com.moko.operationError",
                code: -999,
                userInfo: ["errorInfo": message])
    }
}
