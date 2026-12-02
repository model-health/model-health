# Model Health Camera iOS Example

A minimal SwiftUI app built on the Model Health Camera SDK (`ModelHealthCapture`). The phone joins a Model Health session by scanning the QR code shown in the web app, then records and uploads videos when the session tells it to. There is no local start or stop button: recording is driven from the web app.

The example shows what a host app has to do: clean up at launch, show the camera preview, connect from a scanned QR code, keep the screen awake during a session, report events and errors, and list videos still waiting to upload (retry, stop, delete).

## Requirements

- iPhone with iOS 15.0+ (a physical device; the simulator has no camera)
- Xcode 16.0+
- An Apple Developer account to sign the app
- A Model Health account to create sessions in the web app

No API key is needed: the phone only talks to the session it joins.

## Configuration

Open the project:

```bash
open CaptureExample.xcodeproj
```

The SDK is fetched automatically via Swift Package Manager from [model-health-capture-swift](https://github.com/model-health/model-health-capture-swift).

In the **CaptureExample** target, open **Signing & Capabilities** and:

1. Select your **Team**.
2. Change the **Bundle Identifier** from `com.example.CaptureExample` to one you own.

## Launch

1. Connect your iPhone, select it in Xcode's toolbar and press **Run** (⌘R).
2. Allow camera and microphone access when asked. The camera is required. Without the microphone the app still records, without sound, and shows a warning.
3. In the Model Health web app, start a session and open its QR code.
4. Point the phone at the QR code. Once connected, mount the phone on a tripod and continue in the web app. Recording and uploads follow the session.

Keep the app in the foreground while videos upload. Videos that have not finished uploading are listed on screen and resume on the next launch.

## Local backend

By default the SDK only accepts session links on `modelhealth.io` over https. To test against another backend, add its host to `allowedHosts` in the `CaptureConfiguration` in `CaptureModel.swift`. Debug builds of the example also accept plain http session links (`allowsInsecureSessionLinks: true`); never ship that. iOS itself still blocks cleartext http: for a backend on your local network, also add `NSAppTransportSecurity` with `NSAllowsLocalNetworking` set to `YES` to `Info.plist` while you test.
