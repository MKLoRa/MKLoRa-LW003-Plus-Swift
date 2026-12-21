# LW003-B-PLUS iOS SDK & UI Guide (Swift)

* This package only supports devices based on LW003-B-PLUS.
* It is the Swift version of the Objective-C module `MKLoRaWAN-AI`, and contains **both the SDK layer and the UI layer**.

## Contents

| Folder | Description |
| --- | --- |
| `Sources/MKLoRaWANAISwift/SDK` | SDK layer: scanning, connection, data reading and device configuration |
| `Sources/MKLoRaWANAISwift/Common` | Shared objects: bundle resource, connect model, cloud service injection point, notification names |
| `Sources/MKLoRaWANAISwift/Pages` | UI layer: scan page, tab bar page, BLE gateway settings, general/device settings pages |
| `Sources/MKLoRaWANAISwift/Assets` | Image resources (`ai_*`) |

## Design instructions

* We divide the communications between SDK and devices into two stages: Scanning stage, Connection stage.
* For ease of understanding, let's take a look at the related classes and the relationships between them.

`MKAISwiftCentralManager`: global manager, check system's bluetooth status, listen status changes, the most important is scan and connect to devices;

`MKAISwiftInterface`: when the device is successfully connected, the device data can be read through the interfaces in `MKAISwiftInterface+Read.swift`;

`MKAISwiftInterface` (Config): when the device is successfully connected, you can configure the device through the interfaces in `MKAISwiftInterface+Config.swift`;

## Scanning Stage

In this stage, `MKAISwiftCentralManager` will scan and analyze the advertisement data of LW003-B-PLUS devices.

Each scanned device is reported as a dictionary:

```swift
[
    "rssi": -55,                        // Int, RSSI
    "peripheral": CBPeripheral,         // the peripheral, use it to connect
    "deviceName": "LW003-B-PLUS",        // String, local name
    "deviceType": "00",                 // String, "00": LR1110, "10": L76
    "txPower": -55,                     // Int (dBm), may be "" if not advertised
    "voltage": "3.333",                 // String, V
    "triggerMode": "1",                 // String
    "lowPower": false,                  // Bool, low power status
    "needPassword": true,               // Bool, whether a password is required to connect
    "macAddress": "AA:BB:CC:DD:EE:FF",  // String
    "connectable": true                 // Bool
]
```

## Connection Stage

The device broadcast information includes whether a password is required when connecting.

1. Enter the password to connect, then call the following method to connect:
   `connectPeripheral(_:password:sucBlock:failedBlock:)`
2. You do not need to enter a password to connect, call the following method to connect:
   `connectPeripheral(_:sucBlock:failedBlock:)`

# Get Started

### Development environment:

* Xcode 16 or higher;
* iOS 18.0 or higher (the package declares `platforms: [.iOS(.v18)]`).

### Import to Project

Swift Package Manager

`MKLoRaWANAISwift` is available through Swift Package Manager. Add the following line to your `Package.swift` dependencies:

```swift
.package(url: "https://github.com/MOKO-iOS-Base-Library/MKLoRaWANSwift-AD.git", branch: "main")
```

Or add it via Xcode: File → Add Package Dependencies... and enter the repository URL.

Then import the module:

```swift
import MKLoRaWANAISwift
```

Add the bluetooth usage description to your `Info.plist`:

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth is required to communicate with the device.</string>
```

## Dependencies

| Package | Purpose |
| --- | --- |
| `MKSwiftBleModule` | BLE base central manager |
| `MKBaseSwiftModule` | Macros / helpers (font, color, layout, validation) |
| `MKSwiftCustomUI` | Base view controller, base table view, cells, alert, picker, HUD |
| `MKLoRaSwiftCommonModule` | Shared LoRa pages (LoRa, LoRa settings, BLE settings, device info, debugger, OTA, about) |
| `SnapKit` | Auto layout |
| `IQKeyboardManagerSwift` | Keyboard avoiding (replaces `MLInputDodger`) |

## Start Developing (SDK)

### Get the shared instance of the manager

```swift
let manager = MKAISwiftCentralManager.shared
```

#### 1. Start scanning task to find devices around you

Set the scan delegate and implement the related delegate methods:

```swift
manager.delegate = self
```

```swift
extension ViewController: MKAISwiftCentralManagerScanDelegate {

    func mk_ai_receiveDevice(_ deviceModel: [String: Any]) {
        // deviceModel is described in "Scanning Stage"
    }

    func mk_ai_startScan() {}

    func mk_ai_stopScan() {}
}
```

Start / stop scanning:

```swift
manager.startScan()
manager.stopScan()
```

#### 2. Connect to device

```swift
/// Connect device function
/// - Parameters:
///   - peripheral: peripheral
///   - password: Device connection password, 8 characters long ascii code
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              password: String,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)

/// Connect device function (no password)
public func connectPeripheral(_ peripheral: CBPeripheral?,
                              sucBlock: @escaping (CBPeripheral) -> Void,
                              failedBlock: @escaping (Error) -> Void)
```

```swift
let peripheral = deviceModel["peripheral"] as? CBPeripheral
MKAISwiftCentralManager.shared.connectPeripheral(peripheral,
                                                 password: "12345678",
                                                 sucBlock: { peripheral in
    // connected
}, failedBlock: { error in
    // (error as NSError).userInfo["errorInfo"]
})
```

Disconnect the device:

```swift
MKAISwiftCentralManager.shared.disconnect()
```

#### 3. Get state

```swift
// .enable / .unable
let status = MKAISwiftCentralManager.shared.centralStatus()

// .unknow / .connecting / .connected / .connectedFailed / .disconnect
let connectStatus = MKAISwiftCentralManager.shared.connectStatus
```

Notifications:

* `mk_ai_centralManagerStateChangedNotification` — the bluetooth status of the phone changes.
* `mk_ai_peripheralConnectStateChangedNotification` — the device connection status changes.
* `mk_ai_deviceDisconnectTypeNotification` — the disconnect reason, read `userInfo["type"]`:

```swift
@objc private func disconnectTypeNotification(_ note: Notification) {
    let type = note.userInfo?["type"] as? String
    /*
     After connecting the device, if no password is entered within one minute, it returns 0x01.
     The device has no data communication for three consecutive minutes, it returns 0x02,
     and the shutdown protocol is sent to make the device shut down and return 0x03.
     Reset the device, return 0x04. After successful password change, it returns 0x05.
     */
}
```

#### 4. Monitor the log of device operation

```swift
let success = MKAISwiftCentralManager.shared.notifyLogData(true)
MKAISwiftCentralManager.shared.logDelegate = self
```

```swift
extension ViewController: MKAISwiftCentralManagerLogDelegate {

    func mk_ai_receiveLog(_ deviceLog: String) {
        // deviceLog is an ASCII string.
    }
}
```

#### 5. Read data from the device

All read interfaces are declared in `MKAISwiftInterface+Read.swift`. Every interface uses the same callback style:

```swift
MKAISwiftInterface.ai_readDeviceModel(sucBlock: { returnData in
    if let result = returnData as? [String: Any],
       let data = result["result"] as? [String: Any] {
        print(data)
    }
}, failedBlock: { error in
    // handle error
})
```

```swift
// Read the mac address: {"macAddress": "AA:BB:CC:DD:EE:FF"}
MKAISwiftInterface.ai_readMacAddress(sucBlock: { returnData in
}, failedBlock: { error in
})

// Read the scan report strategy
MKAISwiftInterface.ai_readScanReportStrategy(sucBlock: { returnData in
}, failedBlock: { error in
})
```

Read interfaces are grouped as follows (the full list and the returned dictionary of each interface are documented in `MKAISwiftInterface+Read.swift`): Device Service Information / System / Battery / Ble Params / 模式相关参数 / Scan Filter / LoRaWAN / Other application / Scan Params / 蓝牙定位参数, 179 interfaces in total.

#### 6. Configure the device

All configuration interfaces are declared in `MKAISwiftInterface+Config.swift`:

```swift
MKAISwiftInterface.ai_configDeviceName("LW003-B-PLUS", sucBlock: {
    // success
}, failedBlock: { error in
    // failure
})

MKAISwiftInterface.ai_configLorawanRegion(.eu868, sucBlock: {
}, failedBlock: { error in
})
```

## Start Developing (UI)

### Entry point

`MKAISwiftModuleRouter` replaces the Objective-C `CTMediator` target:

```swift
// Scan page (the root page of the module)
let scanController = MKAISwiftModuleRouter.scanController()

// About page
let aboutController = MKAISwiftModuleRouter.aboutController()
```

Or create it directly:

```swift
let controller = MKAISwiftScanController()
let navController = MKSwiftBaseNavigationController(rootViewController: controller)
window?.rootViewController = navController
```

### Page flow

```
MKAISwiftScanController
        │  (password verification + connect)
        ▼
MKAISwiftTabBarController
        ├── LORA    : MKLoRaSwiftController      + MKAISwiftLoRaPageModel
        ├── SCANNER : MKAISwiftBleGatewayController
        ├── GENERAL : MKAISwiftGeneralController
        └── DEVICE  : MKAISwiftDeviceSettingController
```

Pages implemented in this package:

| Page | Controller |
| --- | --- |
| Scan | `MKAISwiftScanController` |
| Tab bar | `MKAISwiftTabBarController` |
| BLE gateway settings | `MKAISwiftBleGatewayController` |
| General settings | `MKAISwiftGeneralController` |
| Device settings | `MKAISwiftDeviceSettingController` |
| Device information | `MKAISwiftDeviceInfoController` |
| Battery consumption | `MKAISwiftBatteryConsumptionController` |
| Indicator settings | `MKAISwiftIndicatorSettingController` |
| On/Off settings | `MKAISwiftOnOffSettingsController` |
| Message type | `MKAISwiftMessageTypeController` |
| Selftest | `MKAISwiftSelftestController` |

Pages shared with other LoRa products come from `MKLoRaSwiftCommonModule`, for example
`MKLoRaSwiftController`, `MKLoRaSwiftFullSettingController`, `MKLoRaSwiftApplicationController`,
`MKLoRaSwiftBleSettingsController`, `MKLoRaSwiftDeviceInfoController`, `MKLoRaSwiftDebuggerController`
and `MKLoRaSwiftUpdateController`. Each of them accepts a `pageProtocol` object that is implemented by
this package (`MKAISwiftLoRaPageModel`, `MKAISwiftLoRaSettingModel`, `MKAISwiftLoRaAppSettingModel`,
`MKAISwiftBleSettingsModel`, `MKAISwiftDeviceInfoModel`, `MKAISwiftDebuggerModel`, `MKAISwiftUpdateModel`).

### Cloud service (MOKO IoT DM)

The Objective-C module depends on `MKIoTDM_iOS` for login and for creating devices on the cloud.
The Swift package does not bundle that module; instead the capability is injected:

```swift
MKAISwiftCloudService.shared.service = MyCloudService()
```

`MKAISwiftCloudServiceProtocol` requires `account`, `isLoggedIn`, `showLogin(from:completion:)`,
`showLogout(from:completion:)` and `addLoRaDevice(params:sucBlock:failedBlock:)`.
When no implementation is injected, the LoRa settings page works in "not logged in" mode and
`Server Platform` related operations report an error.

### Keyboard handling

`MLInputDodger` is replaced by `IQKeyboardManagerSwift`. Pages that contain text fields call
`MKLoRaSwiftKeyboardManager.registerDodgeView(view)` in `viewDidLoad`, the same way as
`MKLoRaSwiftCommonModule`.

## Migration notes (Objective-C → Swift)

| Objective-C | Swift |
| --- | --- |
| `MKAICentralManager` | `MKAISwiftCentralManager` |
| `MKAIInterface` / `MKAIInterface+MKAIConfig` | `MKAISwiftInterface` / `MKAISwiftInterface+Config` |
| `MKAIXxxController` / `Model` / `Cell` | `MKAISwiftXxxController` / `Model` / `Cell` |
| `protocol` property of a controller | `pageProtocol` |
| `LOADICON(@"MKLoRaWAN-AI", ..., @"ai_xxxIcon.png")` | `MKAISwiftResource.icon(name: "ai_xxxIcon")` |
| `CTMediator` target `Target_LoRaWANAF_Module` | `MKAISwiftModuleRouter` |
| `MKAITabBarController.delegate` | `MKAISwiftTabBarController.afDelegate` |
| `MKIoTDM_iOS` | `MKAISwiftCloudService` injection point |
| `MLInputDodger` | `IQKeyboardManagerSwift` |
| Masonry | SnapKit |

## Changelog

### 1.0.0

* First Swift release, converted from the Objective-C module `MKLoRaWAN-AI`.
* SDK layer: all read interfaces and configuration interfaces of the Objective-C module.
* UI layer: scan page, tab bar page (LORA / SCANNER / GENERAL / DEVICE) and all AF specific settings pages.
