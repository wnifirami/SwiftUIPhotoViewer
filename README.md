
<div align="center">

# SwiftUIPhotoViewer

### Apple Photos-style image viewing, made simple.

A lightweight, customizable, full-screen photo and image viewer for SwiftUI with seamless hero transitions, pinch-to-zoom, interactive dismissal, animated GIF support, and zero external dependencies.

[![Swift](https://img.shields.io/badge/Swift-5.9%2B-F05138?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![Platform](https://img.shields.io/badge/Platform-iOS%2017%2B-blue?style=flat-square&logo=apple)](https://developer.apple.com/ios/)
[![SwiftUI](https://img.shields.io/badge/SwiftUI-Compatible-007AFF?style=flat-square)](https://developer.apple.com/xcode/swiftui/)
[![SPM](https://img.shields.io/badge/SPM-Compatible-success?style=flat-square)](https://swift.org/package-manager/)
[![License](https://img.shields.io/badge/License-MIT-green?style=flat-square)](LICENSE)
[![GitHub Stars](https://img.shields.io/github/stars/wnifirami/SwiftUIPhotoViewer?style=flat-square)](https://github.com/wnifirami/SwiftUIPhotoViewer/stargazers)

[Features](#features) •
[Installation](#installation) •
[Quick Start](#quick-start) •
[Configuration](#configuration) •
[API Reference](#api-reference)

<br/>

<img src="https://github.com/user-attachments/assets/aabdc1fe-96cc-4355-a6d7-9c754afc210f" width="300" alt="SwiftUI full-screen photo viewer with hero animations, pinch-to-zoom and interactive dismissal" />

<br/>

**Native experience. Smooth animations. Full customization.**

If you find this library useful, consider giving it a ⭐.

</div>

---

## Overview

**SwiftUIPhotoViewer** is an open-source image viewer for iOS that brings an Apple Photos-inspired viewing experience to SwiftUI applications.

Building a full-screen photo gallery with smooth thumbnail transitions, zooming, interactive gestures, and customizable overlays can be challenging.

SwiftUIPhotoViewer handles that complexity for you, allowing you to focus on building your application.

It combines SwiftUI with UIKit's powerful scroll-view capabilities to deliver smooth image interactions while keeping the public API simple and flexible.

## Features

| Feature | Description |
|---|---|
| 🎬 Hero transitions | Smooth thumbnail-to-fullscreen expand and collapse animations with spring transitions. |
| 🔍 Pinch-to-zoom | UIScrollView-backed zooming with configurable maximum zoom scales. |
| 👆 Interactive dismissal | Drag down to dismiss the viewer and animate back to the original thumbnail. |
| 🖼️ Photo gallery | Navigate between multiple photos in a full-screen viewer. |
| 🎞️ Animated GIFs | Display animated images using image data. |
| 📝 Rich captions | Gradient caption overlays with attributed titles, summaries, and credits. |
| 🎨 Customizable UI | Provide custom captions and titles. |
| ⚙️ Lifecycle callbacks | Respond to navigation and dismissal events. |
| ♿️ Accessibility | VoiceOver labels, swipe-to-page, escape-to-dismiss, named zoom actions, Reduce Motion cross-fade. |
| 📦 Swift Package Manager | Integrate directly into your SwiftUI project. |
| 🪶 Zero dependencies | Built entirely with SwiftUI and UIKit. |

## Requirements

| Requirement | Minimum version |
|---|---|
| iOS | 17.0 |
| Swift | 5.9 |
| Xcode | 15.0 |

## Installation

### Swift Package Manager

SwiftUIPhotoViewer can be integrated using Swift Package Manager.

#### Xcode

1. Open your project in Xcode.
2. Select **File → Add Package Dependencies**.
3. Enter the repository URL:

```text
https://github.com/wnifirami/SwiftUIPhotoViewer.git
```

4. Select **Up to Next Major Version** from `1.0.0`.
5. Add the library to your application target.

#### Package.swift

Add the following dependency to your package manifest:

```swift
dependencies: [
    .package(
        url: "https://github.com/wnifirami/SwiftUIPhotoViewer.git",
        from: "1.0.0"
    )
]
```

Then add the library product to your target:

```swift
.target(
    name: "YourApp",
    dependencies: [
        .product(
            name: "SwiftUIPhotoViewer",
            package: "SwiftUIPhotoViewer"
        )
    ]
)
```

## Quick Start

### 1. Import the library

```swift
import SwiftUI
import UIKit
import SwiftUIPhotoViewer
```

### 2. Create your photo model

Conform your photo model to the `PhotoViewerPhoto` protocol.

```swift
final class MyPhoto: PhotoViewerPhoto {

    let image: UIImage?

    init(_ image: UIImage?) {
        self.image = image
    }
}
```

All optional photo properties have default implementations, so you only need to implement the properties your application requires.

### 3. Present the photo viewer

Add `PhotoViewerView` to a `ZStack` containing your photo gallery.

```swift
struct ContentView: View {

    @State private var openIndex: Int? = nil
    @State private var currentIndex: Int = 0

    private let photos = [
        MyPhoto(UIImage(named: "photo1"))
    ]

    var body: some View {
        ZStack {
            galleryView

            if openIndex != nil {
                PhotoViewerView(
                    photos: photos,
                    openIndex: $openIndex,
                    sourceFrameProvider: { _ in
                        thumbnailFrame
                    },
                    currentVisibleIndex: $currentIndex
                )
            }
        }
    }
}
```

In this integration example:

- `galleryView` represents your existing photo gallery.
- `thumbnailFrame` represents the source thumbnail's frame.
- `openIndex` controls which photo is opened.
- `currentVisibleIndex` tracks the currently displayed photo.
- `sourceFrameProvider` provides the thumbnail frame used for the hero transition.

See the included example application for a complete gallery implementation.

### Identity-based source frames

If `photos` can change while the viewer is open (insertions, reordering), look up thumbnail frames by photo identity instead of index. The viewer stays on the same photo and dismisses to that photo's thumbnail.

```swift
PhotoViewerView(
    photos: photos,
    openIndex: $openIndex,
    sourceFrameForPhotoID: { photoID in
        thumbnailFrames[photoID] ?? .zero
    },
    currentVisibleIndex: $currentIndex
)
```

The identifier is `AnyHashable(photo.id)` when your photo class conforms to `Identifiable`, otherwise `AnyHashable(ObjectIdentifier(photo))`. Returning `.zero` (no thumbnail on screen) makes the viewer fade and scale instead of flying to a thumbnail.

### Simple presentation without hero animations

If you don't need thumbnail-to-fullscreen transitions, use the built-in SwiftUI view modifier:

```swift
myView
    .photoViewer(
        isPresented: $isPresented,
        photos: photos
    )
```

`initialIndex` (default `0`) and `configuration` are optional:

```swift
myView
    .photoViewer(
        isPresented: $isPresented,
        photos: photos,
        initialIndex: 2,
        configuration: configuration
    )
```

This is useful when presenting photos from an existing SwiftUI view without managing thumbnail frames.

## Configuration

SwiftUIPhotoViewer is designed to be flexible without requiring changes to its internal implementation.

Use `PhotoViewerConfiguration` to customize the appearance and behavior of the viewer.

Configuration properties are optional. When a property is not provided, the viewer uses its built-in default behavior.

```swift
var configuration = PhotoViewerConfiguration()

configuration.titleProvider = { _, index, total in
    "\(index + 1) / \(total)"
}

configuration.maximumZoomScaleProvider = { _ in
    5.0
}

configuration.onDidDismiss = {
    print("Photo viewer dismissed")
}
```

Pass the configuration to your viewer:

```swift
PhotoViewerView(
    photos: photos,
    openIndex: $openIndex,
    sourceFrameProvider: { _ in frame },
    configuration: configuration,
    currentVisibleIndex: $currentIndex
)
```

### Custom captions

Replace the built-in gradient caption with your own SwiftUI view using `captionViewProvider`.

```swift
configuration.captionViewProvider = { _ in
    AnyView(
        Text("Your custom caption")
            .font(.headline)
            .foregroundStyle(.white)
            .padding()
    )
}
```

### Custom title

```swift
configuration.titleProvider = { _, index, total in
    "Photo \(index + 1) of \(total)"
}
```

### Custom zoom scale

```swift
configuration.maximumZoomScaleProvider = { _ in
    5.0
}
```

### Navigation events

```swift
configuration.onNavigate = { _, index in
    print("Current photo: \(index)")
}
```

## API Reference

### PhotoViewerView parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `photos` | `[any PhotoViewerPhoto]` | — | Photos to display (required). |
| `openIndex` | `Binding<Int?>` | — | Index of the photo to open; set to `nil` on dismissal. |
| `sourceFrameProvider` | `(Int) -> CGRect` | — | Thumbnail frame by index, in global coordinates. Use this **or** `sourceFrameForPhotoID`. |
| `sourceFrameForPhotoID` | `(AnyHashable) -> CGRect` | — | Thumbnail frame by photo identity. Re-queried at dismissal. |
| `configuration` | `PhotoViewerConfiguration` | `.init()` | Callbacks and overrides. |
| `currentVisibleIndex` | `Binding<Int>` | — | Index of the photo currently shown. |

### Accessibility

- The photo is a single VoiceOver element labelled with `viewerAccessibilityLabel`, or "Photo X of Y" when `nil`.
- Swipe up / down (adjustable) moves to the next / previous photo and announces the position.
- The two-finger scrub (escape) gesture dismisses the viewer.
- Named actions: "Zoom in" / "Reset zoom", plus "Photo options" when `longPressHandler` is set.
- While VoiceOver is running, tapping the photo no longer hides the overlay. The close button has a 44 pt hit target and the label "Close".
- With Reduce Motion enabled, the hero spring is replaced by a short cross-fade.

### PhotoViewerConfiguration

#### Lifecycle callbacks

| Property | Signature | Description |
|---|---|---|
| `onWillDismiss` | `() -> Void` | Called before the dismissal animation begins. |
| `onDidDismiss` | `() -> Void` | Called after the viewer has been removed. |
| `onNavigate` | `(PhotoViewerPhoto, Int) -> Void` | Called when the visible photo changes, including when the open photo is removed and its neighbour takes its place. Not called when only the index shifts (e.g. a photo before the current one is removed). |

#### Appearance and behavior

| Property | Signature | Description |
|---|---|---|
| `titleProvider` | `(PhotoViewerPhoto, Int, Int) -> String?` | Overrides the navigation title. Defaults to "X of Y". |
| `captionViewProvider` | `(PhotoViewerPhoto) -> AnyView?` | Replaces the built-in gradient caption. |
| `maximumZoomScaleProvider` | `(PhotoViewerPhoto) -> CGFloat` | Configures the maximum zoom scale for each photo. Defaults to 3.0. |
| `longPressHandler` | `(PhotoViewerPhoto) -> Bool` | Handles long-press gestures. Return `true` to suppress the default copy-to-pasteboard behavior. |

### PhotoViewerPhoto

The `PhotoViewerPhoto` protocol defines the image content and metadata displayed by the viewer.

```swift
public protocol PhotoViewerPhoto: AnyObject {

    var imageData: Data? { get }

    var image: UIImage? { get }

    var placeholderImage: UIImage? { get }

    var attributedCaptionTitle: NSAttributedString? { get }

    var attributedCaptionSummary: NSAttributedString? { get }

    var attributedCaptionCredit: NSAttributedString? { get }

    var viewerAccessibilityLabel: String? { get }
}
```

| Property | Description |
|---|---|
| `imageData` | Raw image data, including animated GIFs. Takes priority over `image`. |
| `image` | The image displayed by the viewer. |
| `placeholderImage` | Placeholder image displayed while content is loading. |
| `attributedCaptionTitle` | Attributed caption title. |
| `attributedCaptionSummary` | Attributed caption description. |
| `attributedCaptionCredit` | Attributed photo credit. |
| `viewerAccessibilityLabel` | VoiceOver description. `nil` → "Photo X of Y". |

All properties have default implementations returning `nil`.

Conform your class to `Identifiable` to give photos a stable identity across instances; otherwise object identity is used.

Implement only the properties needed by your application.

## Use Cases

SwiftUIPhotoViewer is suitable for:

- Photo gallery applications
- Social media applications
- News and editorial applications
- E-commerce product image galleries
- Photography portfolios
- Travel and real estate applications
- Messaging application image previews
- Custom full-screen image viewers

## Project Structure

```text
SwiftUIPhotoViewer/
├── Package.swift
├── SwiftUIPhotoViewer.xcodeproj/
├── Sources/
│   └── SwiftUIPhotoViewer/
│       ├── PhotoViewerView.swift
│       ├── PhotoViewerModifier.swift
│       ├── Configuration/
│       │   └── PhotoViewerConfiguration.swift
│       ├── Models/
│       │   ├── PhotoViewerPhoto.swift
│       │   ├── PhotoViewerPhoto+StableIdentifier.swift
│       │   ├── ZoomAction.swift
│       │   └── ZoomRequest.swift
│       ├── Views/
│       │   ├── ZoomableScrollView.swift
│       │   ├── ZoomScrollView.swift
│       │   ├── HeroOverlayView.swift
│       │   ├── PhotoCaptionView.swift
│       │   └── AttributedLabel.swift
│       └── Helpers/
│           ├── Array+SafeSubscript.swift
│           ├── HeroGeometry.swift
│           ├── PhotoAccessibilityText.swift
│           └── PhotoIndexResolver.swift
├── Example/
│   ├── ExampleApp.swift
│   ├── ContentView.swift
│   ├── DemoPhoto.swift
│   ├── PhotoViewerDemoView.swift
│   └── Assets.xcassets/
├── SwiftUIPhotoViewerTests/
└── SwiftUIPhotoViewerUITests/
```

## Running the Example

Clone the repository:

```bash
git clone https://github.com/wnifirami/SwiftUIPhotoViewer.git
```

Navigate to the project directory:

```bash
cd SwiftUIPhotoViewer
```

Open `SwiftUIPhotoViewer.xcodeproj`, select the **SwiftUIPhotoViewerDemo** scheme, and run it on an iOS 17 or later simulator or device.

The example application demonstrates the viewer's integration, animations, gestures, and customization options.

## Frequently Asked Questions

### Does SwiftUIPhotoViewer require third-party dependencies?

No. It is built entirely using SwiftUI and UIKit.

### Does it support animated GIFs?

Yes. Provide animated image data through the `imageData` property of your photo model.

### Can I customize the caption?

Yes. Use `PhotoViewerConfiguration` to provide your own SwiftUI views.

### Can I use the viewer without hero transitions?

Yes. Use the `.photoViewer()` view modifier for simple presentation without thumbnail-to-fullscreen hero animations.

### Can I control the maximum zoom level?

Yes. Use `maximumZoomScaleProvider` to configure the zoom limit for each photo.

### Does it support UIKit?

The viewer uses UIKit internally for image zooming, while its public integration API is designed for SwiftUI.

## Contributing

Contributions, suggestions, and feedback are welcome!

If you encounter a bug or have a feature request, please [open an issue](https://github.com/wnifirami/SwiftUIPhotoViewer/issues).

Pull requests are also welcome.

## Support the Project

If SwiftUIPhotoViewer helps you build a better photo viewing experience:

- ⭐ Star the repository.
- 🐛 Report bugs and suggest improvements.
- 📢 Share the library with other SwiftUI developers.
- 🤝 Contribute through pull requests.

Your support helps the project grow and reach more developers.

## License

SwiftUIPhotoViewer is available under the MIT license.

See the [LICENSE](LICENSE) file for more information.

---

<div align="center">

**Built for the SwiftUI community.**

Made with ❤️ by [Rami Ounifi](https://github.com/wnifirami)

[![GitHub](https://img.shields.io/badge/GitHub-wnifirami-181717?style=flat-square&logo=github)](https://github.com/wnifirami)

© 2026 Rami Ounifi

</div>
