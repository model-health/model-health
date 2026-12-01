# Model Health SDK

SDK for biomechanical analysis from smartphone videos.

## Installation

### Swift Package Manager

```swift
dependencies: [
    .package(url: "https://github.com/model-health/model-health-swift.git", from: "0.11.0")
]
```

### npm

```bash
npm install @modelhealth/modelhealth@0.11.0
```

### npm (3D View)

```bash
npm install @modelhealth/viewer-react@0.11.0
```

### pip

```bash
pip install modelhealth==0.11.0
```

## Examples

| Example | Description |
|---------|-------------|
| [iOS demo app](examples/app/ios/) | SwiftUI app demonstrating the full session workflow using the Swift SDK |
| [iOS camera app](examples/camera/ios/) | SwiftUI app that joins a session by QR code and records using the Camera SDK |
| [TypeScript demo app](examples/app/ts/) | Web app demonstrating the full session workflow using the TypeScript SDK |
| [Python scripts](examples/scripts/python/) | CLI scripts covering recording, analysis, archive download and OpenCap import |
| [Swift scripts](examples/scripts/swift/) | CLI scripts covering recording, analysis, metrics, archive download and session management |
| [TypeScript scripts](examples/scripts/ts/) | CLI scripts covering recording, analysis, metrics, archive download and session management |

## Documentation

Full API Documentation: [sdk.modelhealth.io](https://sdk.modelhealth.io)

## Latest Release

Version 0.11.0
