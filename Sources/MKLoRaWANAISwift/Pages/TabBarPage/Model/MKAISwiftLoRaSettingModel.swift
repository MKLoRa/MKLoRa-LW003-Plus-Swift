//
//  MKAISwiftLoRaSettingModel.swift
//  MKLoRaWANAISwift
//
//  Created by aa on 2026/12/21.
//

import UIKit

import MKBaseSwiftModule
import MKLoRaSwiftCommonModule

/// 对应 OC `MKAILoRaSettingConfigModel`
public class MKAISwiftLoRaSettingConfigModel {

    public var supportClassType = true

    public var supportMessageType = false

    public var supportServerPlatform = false

    public var supportMaxRetransmissionTimes = false

    public var supportADRACK = true

    public var supportTransmissions = false

    public init() {}
}

/// LoRa 设置页面数据模型（对应 OC `MKAILoRaSettingModel`）
/// OC 的 LoRa 页入口是 LoRa 全功能设置页 `MKLoRaFullSettingController`，因此这里实现 `MKLoRaSwiftFullSettingPageProtocol`
public class MKAISwiftLoRaSettingModel: MKLoRaSwiftFullSettingPageProtocol {

    public let configModel = MKAISwiftLoRaSettingConfigModel()

    /// 1:ABP,2:OTAA
    public var modem = 1

    /// OTAA模式/ABP模式
    public var devEUI = ""

    /// OTAA模式/ABP模式
    public var appEUI = ""

    /// OTAA模式
    public var appKey = ""

    /// OTAA模式/ABP模式
    public var devAddr = ""

    /// OTAA模式/ABP模式
    public var nwkSKey = ""

    /// OTAA模式/ABP模式
    public var appSKey = ""

    /// 0:AS923
    /// 1:AU915
    /// 2:EU868
    /// 3:KR920
    /// 4:IN865
    /// 5:US915
    /// 6:RU864
    /// 7:AS923-1
    /// 8:AS923-2
    /// 9:AS923-3
    /// 10:AS923-4
    public var region = 0

    /// 0:Class A，1:Class C
    public var classType = 0

    /// 0:非确认帧，1:确认帧，当前设备不显示该配置
    public var messageType = 0

    /// 底部是否需要高级选项
    public var needAdvanceSetting = true

    /// 底部高级选项是否打开(needAdvanceSetting == true情况下)
    public var advancedStatus = false

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。US915默认显示值为8-15；AU915默认显示值为8-15；CN470默认显示值为0-7.
    public var CHL = 0

    /// 当频段选择为US915、AU915和CN470时，CH设置项显示。US915默认显示值为8-15；AU915默认显示值为8-15；CN470默认显示值为0-7.
    public var CHH = 0

    //EU868,CN779, EU433,RU864
    public var dutyIsOn = false

    /// It is only used for CN470, CN779, EU433, EU868,KR920, IN865, RU864
    /// 0~15
    public var join: Int? = 0

    public var adrIsOn = false

    /// 1/2
    public var transmissions: Int? = 1

    public var DRL: Int? = 0

    public var DRH: Int? = 0

    /// 0~3
    public var retransmission: Int? = 0

    /// 1~255
    public var ackLimit: String? = ""

    /// 1~255
    public var ackDelay: String? = ""

    private let readQueue = DispatchQueue(label: "loraParamsQueue")

    private let semaphore = DispatchSemaphore(value: 0)

    public init() {
        needAdvanceSetting = true
        modem = 1
    }

    // MARK: - public method

    public func currentRegion() -> Int {
        let region = self.region
        return (region >= 2 ? region + 3 : region)
    }

    public func regionList() -> [String] {
        ["AS923", "AU915", "EU868", "KR920", "IN865", "US915", "RU864", "AS923-1", "AS923-2", "AS923-3", "AS923-4"]
    }

    public func regionListIndex() -> Int {
        region
    }

    /// 用户主动选择了region，底部高级设置需要按照需求设置为默认值
    public func configAdvanceSettingDefaultParams() {
        CHL = 0
        if region == 1 || region == 5 {
            //AU915、US915
            CHL = 8
            CHH = 15
        } else if region == 2 || region == 3 || region == 4 {
            //EU868、KR920、IN865
            CHH = 2
        } else if region == 0 || region == 6 || region == 7
                    || region == 8 || region == 9 || region == 10 {
            //AS923、RU864、AS923-1、AS923-2、AS923-3、AS923-4
            CHH = 1
        }
        dutyIsOn = false

        adrIsOn = true
        if region == 0 || region == 1 || region == 7
            || region == 8 || region == 9 || region == 10 {
            //AS923、AU915、AS923-1、AS923-2、AS923-3、AS923-4
            join = 2
            DRL = 2
            DRH = 2
        } else {
            join = 0
            DRL = 0
            DRH = 0
        }
    }

    public func CHLValueList() -> [String] {
        if region == 1 || region == 5 {
            //AU915、US915
            return loadStringWithMaxValue(63)
        }
        if region == 2 || region == 3 || region == 4 {
            //EU868、KR920、IN865
            return loadStringWithMaxValue(2)
        }
        //RU864、AS923
        return loadStringWithMaxValue(1)
    }

    public func CHHValueList() -> [String] {
        let chlList = CHLValueList()
        guard CHL < chlList.count else { return [] }
        return Array(chlList[CHL...])
    }

    public func DRValueList() -> [String] {
        if region == 0 || region == 7
            || region == 8 || region == 9 || region == 10 {
            //AS923、AS923-1、AS923-2、AS923-3、AS923-4
            return ["2", "3", "4", "5"]
        }
        if region == 1 {
            //AU915
            return ["2", "3", "4", "5", "6"]
        }
        if region == 5 {
            //US915
            return loadStringWithMaxValue(4)
        }
        return loadStringWithMaxValue(5)
    }

    public func DRLValueList() -> [String] {
        DRValueList()
    }

    public func DRHValueList() -> [String] {
        let drlList = DRLValueList()
        var lowIndex = 0
        for (i, value) in drlList.enumerated() where DRL == Int(value) {
            lowIndex = i
            break
        }
        guard lowIndex < drlList.count else { return [] }
        return Array(drlList[lowIndex...])
    }

    // MARK: - readData

    public func readData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.readModem() {
                self.operationFailedBlockWithMsg("Read Modem Error", block: failedBlock)
                return
            }
            if !self.readRegion() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readClassType() {
                self.operationFailedBlockWithMsg("Read Class Type Error", block: failedBlock)
                return
            }
            if !self.readDevEUI() {
                self.operationFailedBlockWithMsg("Read DevEUI Error", block: failedBlock)
                return
            }
            if !self.readAppEUI() {
                self.operationFailedBlockWithMsg("Read AppEUI Error", block: failedBlock)
                return
            }
            if !self.readAppKey() {
                self.operationFailedBlockWithMsg("Read AppKey Error", block: failedBlock)
                return
            }
            if !self.readDevAddr() {
                self.operationFailedBlockWithMsg("Read Region Error", block: failedBlock)
                return
            }
            if !self.readAppSkey() {
                self.operationFailedBlockWithMsg("Read AppSKEY Error", block: failedBlock)
                return
            }
            if !self.readNwkSkey() {
                self.operationFailedBlockWithMsg("Read NWKSKEY Error", block: failedBlock)
                return
            }
            if !self.needAdvanceSetting {
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.region == 1 || self.region == 5 {
                //US915、AU915
                if !self.readCHValue() {
                    self.operationFailedBlockWithMsg("Read CH Error", block: failedBlock)
                    return
                }
            }
            //Duty-cycle
            if self.region == 2 || self.region == 6 {
                //EU868,RU864
                if !self.readDutyStatus() {
                    self.operationFailedBlockWithMsg("Read Duty Cycle Error", block: failedBlock)
                    return
                }
            }
            if self.region == 2 || self.region == 3
                || self.region == 4 || self.region == 6 {
                //EU868,KR920, IN865, RU864
                if !self.readJoinValue() {
                    self.operationFailedBlockWithMsg("Read Dr For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.readUplinkStrategy() {
                self.operationFailedBlockWithMsg("Read Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.readACKLimit() {
                self.operationFailedBlockWithMsg("Read ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.readACKDelay() {
                self.operationFailedBlockWithMsg("Read ADR ACK DELAY Error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - configData

    public func configData(sucBlock: @escaping () -> Void, failedBlock: @escaping (NSError) -> Void) {
        readQueue.async {
            if !self.checkParams() {
                self.operationFailedBlockWithMsg("Opps！Save failed. Please check the input characters and try again.", block: failedBlock)
                return
            }
            if !self.configModem() {
                self.operationFailedBlockWithMsg("Config Modem Error", block: failedBlock)
                return
            }
            if !self.configRegion() {
                self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                return
            }
            if !self.configClassType() {
                self.operationFailedBlockWithMsg("Config Class Type Error", block: failedBlock)
                return
            }
            if !self.configDevEUI() {
                self.operationFailedBlockWithMsg("Config DevEUI Error", block: failedBlock)
                return
            }
            if !self.configAppEUI() {
                self.operationFailedBlockWithMsg("Config AppEUI Error", block: failedBlock)
                return
            }
            if self.modem == 1 {
                //ABP
                if !self.configDevAddr() {
                    self.operationFailedBlockWithMsg("Config Region Error", block: failedBlock)
                    return
                }
                if !self.configAppSkey() {
                    self.operationFailedBlockWithMsg("Config AppSKEY Error", block: failedBlock)
                    return
                }
                if !self.configNwkSkey() {
                    self.operationFailedBlockWithMsg("Config NWKSKEY Error", block: failedBlock)
                    return
                }
            } else if self.modem == 2 {
                //OTAA
                if !self.configAppKey() {
                    self.operationFailedBlockWithMsg("Config AppKey Error", block: failedBlock)
                    return
                }
            }

            if !self.needAdvanceSetting {
                if !self.restartDevice() {
                    self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                    return
                }
                DispatchQueue.main.async {
                    sucBlock()
                }
                return
            }
            if self.region == 1 || self.region == 5 {
                //AU915、US915
                if !self.configCHValue() {
                    self.operationFailedBlockWithMsg("Config CH Error", block: failedBlock)
                    return
                }
            }
            if self.region == 2 || self.region == 6 {
                //EU868,RU864
                if !self.configDutyStatus() {
                    self.operationFailedBlockWithMsg("Config Duty Cycle Error", block: failedBlock)
                    return
                }
            }

            if self.region == 2 || self.region == 3
                || self.region == 4 || self.region == 6 {
                //EU868,KR920, IN865, RU864
                if !self.configJoinValue() {
                    self.operationFailedBlockWithMsg("Config DR For Join Error", block: failedBlock)
                    return
                }
            }
            if !self.configUplinkStrategy() {
                self.operationFailedBlockWithMsg("Config Uplink  Strategy Error", block: failedBlock)
                return
            }
            if !self.configACKLimit() {
                self.operationFailedBlockWithMsg("Config ADR ACK LIMIT Error", block: failedBlock)
                return
            }
            if !self.configACKDelay() {
                self.operationFailedBlockWithMsg("Config ADR ACK DELAY Error", block: failedBlock)
                return
            }
            if !self.restartDevice() {
                self.operationFailedBlockWithMsg("Connect network error", block: failedBlock)
                return
            }
            DispatchQueue.main.async {
                sucBlock()
            }
        }
    }

    // MARK: - interface

    private func readModem() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanModem(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.modem = Int(MKValid.safeString(result?["modem"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configModem() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configModem(MKAISwiftLoRaWANModem(rawValue: modem - 1) ?? .abp, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readRegion() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanRegion(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let region = Int(MKValid.safeString(result?["region"])) ?? 0
            self.region = self.exchangeRegion(region)
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configRegion() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configRegion(MKAISwiftLoRaWANRegion(rawValue: region) ?? .as923, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readClassType() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanClassType(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            let classType = Int(MKValid.safeString(result?["classType"])) ?? 0
            if classType == 2 {
                self.classType = 1
            } else {
                self.classType = 0
            }
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configClassType() -> Bool {
        var success = false
        var classType = MKAISwiftLoRaWANClassType.classA
        if self.classType == 1 {
            classType = .classC
        }
        MKAISwiftInterface.ai_configClassType(classType, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevEUI() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanDEVEUI(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.devEUI = MKValid.safeString(result?["devEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevEUI() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDEVEUI(devEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppEUI() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanAPPEUI(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appEUI = MKValid.safeString(result?["appEUI"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppEUI() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configAPPEUI(appEUI, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppKey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanAPPKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appKey = MKValid.safeString(result?["appKey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppKey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configAPPKEY(appKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDevAddr() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanDEVADDR(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.devAddr = MKValid.safeString(result?["devAddr"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDevAddr() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDEVADDR(devAddr, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readAppSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanAPPSKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.appSKey = MKValid.safeString(result?["appSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configAppSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configAPPSKEY(appSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readNwkSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanNWKSKEY(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.nwkSKey = MKValid.safeString(result?["nwkSkey"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configNwkSkey() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configNWKSKEY(nwkSKey, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readCHValue() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanCH(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.CHL = Int(MKValid.safeString(result?["CHL"])) ?? 0
            self.CHH = Int(MKValid.safeString(result?["CHH"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configCHValue() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configCHL(CHL, CHH: CHH, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readDutyStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanDutyCycleStatus(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.dutyIsOn = (result?["isOn"] as? Bool) ?? false
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configDutyStatus() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDutyCycleStatus(dutyIsOn, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readJoinValue() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanDR(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.join = Int(MKValid.safeString(result?["DR"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configJoinValue() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configDR(join ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readUplinkStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanUplinkStrategy(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.adrIsOn = (result?["isOn"] as? Bool) ?? false
            self.DRL = Int(MKValid.safeString(result?["DRL"])) ?? 0
            self.DRH = Int(MKValid.safeString(result?["DRH"])) ?? 0
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configUplinkStrategy() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configUplinkStrategy(adrIsOn,
                                                    transmissions: 1,
                                                    DRL: DRL ?? 0,
                                                    DRH: DRH ?? 0,
                                                    sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKLimit() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanADRACKLimit(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.ackLimit = MKValid.safeString(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKLimit() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLorawanADRACKLimit(Int(ackLimit ?? "") ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func readACKDelay() -> Bool {
        var success = false
        MKAISwiftInterface.ai_readLorawanADRACKDelay(sucBlock: { returnData in
            success = true
            let result = (returnData as? [String: Any])?["result"] as? [String: Any]
            self.ackDelay = MKValid.safeString(result?["value"])
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func configACKDelay() -> Bool {
        var success = false
        MKAISwiftInterface.ai_configLorawanADRACKDelay(Int(ackDelay ?? "") ?? 0, sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    private func restartDevice() -> Bool {
        var success = false
        MKAISwiftInterface.ai_restartDevice(sucBlock: {
            success = true
            self.semaphore.signal()
        }, failedBlock: { _ in
            self.semaphore.signal()
        })
        _ = semaphore.wait(timeout: .distantFuture)
        return success
    }

    // MARK: - private method

    private func operationFailedBlockWithMsg(_ msg: String, block: @escaping (NSError) -> Void) {
        DispatchQueue.main.async {
            let error = NSError(domain: "loraParams",
                                code: -999,
                                userInfo: ["errorInfo": msg])
            block(error)
        }
    }

    private func checkParams() -> Bool {
        //0:ABP,1:OTAA
        if modem != 1 && modem != 2 {
            return false
        }
        if !MKValid.isStringValid(devEUI) || devEUI.count != 16 {
            return false
        }
        if !MKValid.isStringValid(appEUI) || appEUI.count != 16 {
            return false
        }
        if modem == 1 {
            //ABP
            if !MKValid.isStringValid(devAddr) || devAddr.count != 8 {
                return false
            }
            if !MKValid.isStringValid(nwkSKey) || nwkSKey.count != 32 {
                return false
            }
            if !MKValid.isStringValid(appSKey) || appSKey.count != 32 {
                return false
            }
        } else {
            //OTAA
            if !MKValid.isStringValid(appKey) || appKey.count != 32 {
                return false
            }
        }
        if region < 0 || region > 10 {
            return false
        }

        if classType != 0 && classType != 1 {
            return false
        }

        if needAdvanceSetting {
            if region == 1 || region == 5 {
                if CHL < 0 || CHL > 95 || CHH < CHL || CHH > 95 {
                    return false
                }
            }
            if region == 0 || region == 2 || region == 3 || region == 4
                || region == 7
                || region == 8 || region == 9 || region == 10 {
                //EU868,KR920, IN865, RU864、AS923-1、AS923-2、AS923-3、AS923-4
                if (join ?? 0) < 0 || (join ?? 0) > 5 {
                    return false
                }
            }
            if (DRL ?? 0) < 0 || (DRL ?? 0) > 6 || (DRH ?? 0) < (DRL ?? 0) || (DRH ?? 0) > 6 {
                return false
            }
            if !MKValid.isStringValid(ackLimit) || (Int(ackLimit ?? "") ?? 0) < 1 || (Int(ackLimit ?? "") ?? 0) > 255 {
                return false
            }
            if !MKValid.isStringValid(ackDelay) || (Int(ackDelay ?? "") ?? 0) < 1 || (Int(ackDelay ?? "") ?? 0) > 255 {
                return false
            }
        }
        return true
    }

    private func loadStringWithMaxValue(_ max: Int) -> [String] {
        var list: [String] = []
        for i in 0...max {
            list.append("\(i)")
        }
        return list
    }

    private func exchangeRegion(_ region: Int) -> Int {
        if region == 0 || region == 1 {
            return region
        }
        return (region - 3)
    }

    // MARK: - MKLoRaSwiftFullSettingPageProtocol

    public var supportClassType: Bool {
        configModel.supportClassType
    }

    public var supportMessageType: Bool {
        configModel.supportMessageType
    }

    public var supportServerPlatform: Bool {
        configModel.supportServerPlatform
    }

    public var supportMaxRetransmissionTimes: Bool {
        configModel.supportMaxRetransmissionTimes
    }

    public var supportADRACK: Bool {
        configModel.supportADRACK
    }

    public var supportTransmissions: Bool {
        configModel.supportTransmissions
    }

    public func CHNoteMsg() -> String {
        "*It is only used for US915,AU915"
    }

    public func dutyCycleNoteMsg() -> String {
        "*It is only used for EU868 and RU864. Off: The uplink report interval will not be limit by region freqency. On:The uplink report interval will be limit by region freqency."
    }

    public func DRForJoinNoteMsg() -> String {
        "*It is only used for EU868,KR920, IN865, RU864."
    }

    /// MOKO IoT DM 专用，AF 不支持 ServerPlatform，公共页面加载时会读取这些可选属性
    public var mokoDevEUI: String {
        ""
    }

    public var account: String {
        ""
    }

    public var gatewayEUI: String? {
        get { "" }
        set {}
    }

    public var platform: Int? {
        get { 0 }
        set {}
    }
}
