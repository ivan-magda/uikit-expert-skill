# Moving a Photo Gallery App to the iOS 27 SDK

## Problem Description

A small team maintains an iPhone photo gallery app written in UIKit. They are switching to Xcode 27, so the app will be built with the iOS 27 SDK. The deployment target stays at iOS 17. QA will test the build on iPhones running iOS 26 and iOS 27, on an iPad running the iPhone app, and in iPhone Mirroring on a Mac running macOS 27.

The current code is below. It was written for older SDKs, and one snippet was copied from a WWDC26 session video. The team wants the app to launch and lay out correctly in every environment QA will use, without dropping support for iOS 17.

### AppDelegate.swift

```swift
import UIKit

@main
final class AppDelegate: UIResponder, UIApplicationDelegate {
    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        window = UIWindow(frame: UIScreen.main.bounds)
        window?.rootViewController = UINavigationController(rootViewController: GalleryViewController())
        window?.makeKeyAndVisible()
        return true
    }

    func applicationDidBecomeActive(_ application: UIApplication) {
        AnalyticsService.shared.startSession()
    }
}
```

### GalleryViewController.swift

```swift
import UIKit

final class GalleryViewController: UIViewController {
    private var collectionView: UICollectionView!
    private let infoCard = InfoCardView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Gallery"
        navigationItem.barMinimizationBehavior = .always   // from the WWDC26 sample

        let columns = UIDevice.current.userInterfaceIdiom == .pad ? 5 : 3
        let isLandscape = view.window?.windowScene?.interfaceOrientation.isLandscape ?? false
        let spacing: CGFloat = isLandscape ? 4 : 2
        let itemWidth = (UIScreen.main.bounds.width - spacing * CGFloat(columns - 1)) / CGFloat(columns)
        let thumbnailPixelWidth = itemWidth * UIScreen.main.scale

        let layout = UICollectionViewFlowLayout()
        layout.itemSize = CGSize(width: itemWidth, height: itemWidth)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        collectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        ThumbnailLoader.shared.targetPixelWidth = thumbnailPixelWidth

        // Collection view and info card setup omitted for brevity:
        // the collection view fills the screen above `infoCard`.
    }

    func openInstagramProfile(for username: String) {
        let url = URL(string: "instagram://user?username=\(username)")!
        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            showWebProfile(for: username)
        }
    }

    private func showWebProfile(for username: String) { /* opens a web view */ }
}
```

### InfoCardView.swift

```swift
import UIKit

final class InfoCardView: UIView {
    private let label = UILabel()

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .secondarySystemBackground
        label.translatesAutoresizingMaskIntoConstraints = false
        label.numberOfLines = 0
        addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: layoutMarginsGuide.topAnchor),
            label.bottomAnchor.constraint(equalTo: layoutMarginsGuide.bottomAnchor),
            label.leadingAnchor.constraint(equalTo: layoutMarginsGuide.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: layoutMarginsGuide.trailingAnchor),
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}
```

### Info.plist (relevant keys)

```xml
<key>UIDesignRequiresCompatibility</key>
<true/>
<key>LSApplicationQueriesSchemes</key>
<array>
    <string>instagram</string>
</array>
```

The Info.plist has no other UI-related keys.

## Output Specification

Produce the updated source files: `AppDelegate.swift`, `GalleryViewController.swift`, `InfoCardView.swift`, and any new Swift files the app needs. Then list every Info.plist key you add, change, or remove, with its value. Finish with a short list of what you changed and why. Keep the deployment target at iOS 17, and don't include a full Xcode project.
