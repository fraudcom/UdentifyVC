# UdentifyVC SDK

UdentifyVC lets a customer join a live video call with a Udentify agent from inside your app. The SDK presents the whole call screen, connects the call, shows the agent's video and the customer's own preview, and dismisses itself when the agent ends the session.

## 🚀 Features
- Ready-made call screen with mute and camera switch buttons
- Automatic connection, reconnection and session end
- Agent-controlled microphone, camera switch and flash
- Microphone control from your own UI
- Phone call and screen lock notifications
- Server-side call cancellation with `cancelVideoCall(serverUrl:transactionId:completion:)`
- Mutes the microphone and pauses the call audio while the app is in the background (requires the `audio` background mode)
- Hosts [UdentifyLiveKYC](https://github.com/fraudcom/UdentifyLiveKYC) verification steps during the call

## 📋 Requirements
- iOS 13.0+
- UdentifyCommons from the same release as UdentifyVC

## 📦 Installation

UdentifyVC ships as a prebuilt binary framework. It needs [UdentifyCommons](https://github.com/fraudcom/UdentifyCommons) and the LiveKitWebRTC package.

> [!IMPORTANT]
> Use the same release of UdentifyVC and UdentifyCommons. Mixing releases makes the app fail at launch.

> [!CAUTION]
> Do not add `livekit/client-sdk-swift` to your app. The LiveKit Swift SDK is already compiled into UdentifyVC; adding it again causes duplicate-symbol build errors.

### Swift Package Manager (SPM)
Add the following dependency to your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/fraudcom/UdentifyVC.git", exact: "x.y.z")
]
```

Or in Xcode:
1. Go to **File > Add Package Dependencies**.
2. Enter the repository URL: `https://github.com/fraudcom/UdentifyVC.git`.
3. Select **Exact Version**, enter the release and add the package.

Also add UdentifyCommons at the same version, and LiveKitWebRTC at the exact version UdentifyVC was built against:

```swift
.package(url: "https://github.com/fraudcom/UdentifyCommons.git", exact: "x.y.z"),
.package(url: "https://github.com/livekit/webrtc-xcframework.git", exact: "144.7559.3")
```

### Manual (xcframework)
1. Drag `UdentifyVC.xcframework` and `UdentifyCommons.xcframework` into your project.
2. Set both to **Embed & Sign** under **Targets > General > Frameworks, Libraries, and Embedded Content**.
3. Go to **File > Add Package Dependencies**, enter `https://github.com/livekit/webrtc-xcframework.git` and choose **Exact Version** `144.7559.3`.

### Add the call screen strings
The SDK ships no strings of its own. Add these keys to your `Localizable.strings`. Without them the waiting screen shows the raw keys. Keep the `%d` placeholder when you translate.

```
"udentify_vc_notification_label_default" = "Video Call will be starting, please wait...";
"udentify_vc_notification_label_countdown" = "Video Call will be started in %d sec/s.";
"udentify_vc_notification_label_token_fetch" = "Authorizing the user...";
```

## 🔑 Permissions

Add the camera and microphone descriptions to your `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>This app requires access to the camera for video calling.</string>
<key>NSMicrophoneUsageDescription</key>
<string>This app requires access to the microphone for audio during video calls.</string>
```

> [!IMPORTANT]
> The SDK checks the camera and microphone permissions but never requests them. Request both before you present the call. If one is missing, the call does not start: the controller reports the error and dismisses itself.

```swift
import AVFoundation

func requestVideoCallPermissions(completion: @escaping (Bool) -> Void) {
    AVCaptureDevice.requestAccess(for: .video) { cameraGranted in
        guard cameraGranted else {
            DispatchQueue.main.async { completion(false) }
            return
        }
        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { micGranted in
                DispatchQueue.main.async { completion(micGranted) }
            }
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission { micGranted in
                DispatchQueue.main.async { completion(micGranted) }
            }
        }
    }
}
```

## 📖 Usage

### Import
```swift
import UdentifyVC
import UdentifyCommons
```

### Start a call
Keep the controller as a property for the whole call, and present it once both permissions are granted:

```swift
private var cameraController: VCCameraController?

func startCall() {
    requestVideoCallPermissions { [weak self] granted in
        guard let self = self, granted else { return }

        let cameraController = VCCameraController(
            delegate: self,
            serverURL: "https://your-server-url.com",
            wsURL: "wss://your-websocket-url.com",
            transactionID: "your-transaction-id",
            username: "your-username",
            settings: VCSettings()
        )
        cameraController.modalPresentationStyle = .fullScreen
        self.cameraController = cameraController
        self.present(cameraController, animated: true)
    }
}
```

- **serverURL**: The URL of the Udentify server.
- **wsURL**: The WebSocket URL of the video call service.
- **transactionID**: The Udentify transaction the call is recorded under. Create it on your backend, never on the device.
- **username**: The name the agent sees on the dashboard.
- **settings**: The look of the call screen. `VCSettings()` uses the defaults.

Present the controller or push it on a navigation controller. Do not embed it as a child view controller.

### Delegate methods
```swift
extension YourViewController: VCCameraControllerDelegate {
    func cameraController(_ controller: VCCameraController, didChangeUserState state: UserState) {
        print("User state changed: \(state)")
    }

    func cameraController(_ controller: VCCameraController, participantType: ParticipantType, didChangeState state: ParticipantState) {
        print("\(participantType) changed state to \(state)")
    }

    func cameraController(_ controller: VCCameraController, didFailWithError error: Error) {
        print("Error: \(error.localizedDescription)")
    }

    func cameraControllerDidEndSessionSuccessfully(_ controller: VCCameraController) {
        print("The agent ended the session")
    }

    func cameraControllerDidDismiss(_ controller: VCCameraController) {
        cameraController = nil
    }
}
```

All delegate methods are called on the main thread. The SDK dismisses the call screen itself when the session ends. To end the call from your app:

```swift
cameraController?.dismissController()
```

### Customise the call screen
Pass only the values you want to change:

```swift
let settings = VCSettings(
    backgroundColor: .black,
    muteButtonStyle: VCMuteButtonStyle(mutedColor: .red, unmutedColor: .white),
    requestTimeout: 60
)
```

### Microphone control (optional)
```swift
VCCameraController.setMicrophoneEnabled(false)
let isEnabled = VCCameraController.isMicrophoneEnabled()
VCCameraController.onMicrophoneStateChanged = { [weak self] isEnabled in
    self?.micButton.isSelected = !isEnabled
}
```

### LiveKYC (optional)
A Udentify agent can run OCR, NFC, face and hologram checks during the call. Pass `liveKYCOptions` when you create the controller; see [UdentifyLiveKYC](https://github.com/fraudcom/UdentifyLiveKYC).

## 🛠 Dependencies
- [UdentifyCommons](https://github.com/fraudcom/UdentifyCommons)
- [LiveKitWebRTC](https://github.com/livekit/webrtc-xcframework) `144.7559.3`

## 📄 License

UdentifyVC is proprietary software. Copyright © 2026 Fraud.com International Ltd. All rights reserved. See the [LICENSE](LICENSE) file for more info.

## 🙏 Third-Party Licenses

This project uses the following third-party libraries.

Compiled into UdentifyVC:

### LiveKit Swift SDK
- **License:** Apache License 2.0
- **Repository:** [https://github.com/livekit/client-sdk-swift](https://github.com/livekit/client-sdk-swift)

### SwiftProtobuf
- **License:** Apache License 2.0
- **Repository:** [https://github.com/apple/swift-protobuf](https://github.com/apple/swift-protobuf)

### LiveKit UniFFI
- **License:** Apache License 2.0
- **Repository:** [https://github.com/livekit/livekit-uniffi-xcframework](https://github.com/livekit/livekit-uniffi-xcframework)

Added by your app:

### LiveKitWebRTC
- **License:** MIT License
- **Repository:** [https://github.com/livekit/webrtc-xcframework](https://github.com/livekit/webrtc-xcframework)

For complete third-party license information, please refer to the respective repositories.
