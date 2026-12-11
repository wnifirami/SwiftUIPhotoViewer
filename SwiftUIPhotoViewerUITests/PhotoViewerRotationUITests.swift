import XCTest

final class PhotoViewerRotationUITests: XCTestCase {

    private var app: XCUIApplication!

    private let blackThreshold: Double = 0.06
    private let imageThreshold: Double = 0.15
    private let edgeProbeDistance: CGFloat = 8
    private let animationSettleTime: TimeInterval = 1.2

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
        app = XCUIApplication()
    }

    override func tearDownWithError() throws {
        XCUIDevice.shared.orientation = .portrait
        app = nil
    }

    // MARK: - Orientation sequences

    @MainActor
    func testPortraitToLandscapeLeftFitsWidePhoto() throws {
        try verifyRotation(of: .wide, through: [.landscapeLeft])
    }

    @MainActor
    func testPortraitToLandscapeRightFitsTallPhoto() throws {
        try verifyRotation(of: .tall, through: [.landscapeRight])
    }

    @MainActor
    func testLandscapeLeftToLandscapeRightKeepsTallPhotoCentred() throws {
        try verifyRotation(of: .tall, through: [.landscapeLeft, .landscapeRight])
    }

    @MainActor
    func testLandscapeLeftBackToPortraitFitsWidePhoto() throws {
        try verifyRotation(of: .wide, through: [.landscapeLeft, .portrait])
    }

    @MainActor
    func testLandscapeRightBackToPortraitFitsTallPhoto() throws {
        try verifyRotation(of: .tall, through: [.landscapeRight, .portrait])
    }

    @MainActor
    func testUpsideDownFitsPhotoWhereSupported() throws {
        try XCTSkipUnless(UIDevice.current.userInterfaceIdiom == .pad,
                          "iPhone target does not support portraitUpsideDown")
        try verifyRotation(of: .wide, through: [.portraitUpsideDown, .landscapeLeft, .portraitUpsideDown])
    }

    @MainActor
    func testSquareDemoPhotoIsLetterboxedAfterRotatingToLandscape() throws {
        app.launch()
        app.buttons["Modern Kitchen"].tap()
        waitForAnimations()
        rotate(to: .landscapeLeft)
        try assertPhotoFitted(.square)
    }

    // MARK: - Opening in landscape

    @MainActor
    func testOpeningInLandscapeThenRotatingToPortraitFitsPhoto() throws {
        launchWithTestPhotos()
        rotate(to: .landscapeLeft)
        openViewer()
        try assertPhotoFitted(.wide)
        rotate(to: .portrait)
        try assertPhotoFitted(.wide)
    }

    // MARK: - Zoom

    @MainActor
    func testZoomedPhotoResetsToFitAfterRotation() throws {
        launchWithTestPhotos()
        openViewer()
        app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).doubleTap()
        waitForAnimations()
        try assertPhotoCoversLetterbox(.wide)
        rotate(to: .landscapeLeft)
        try assertPhotoFitted(.wide)
    }

    // MARK: - Paging

    @MainActor
    func testSwipedPageAndOffScreenPageFitAfterRotation() throws {
        launchWithTestPhotos()
        openViewer()
        showPage(of: .tall)
        try assertPhotoFitted(.tall)
        rotate(to: .landscapeLeft)
        try assertPhotoFitted(.tall)
        dragToPage(offset: -1)
        try assertPhotoFitted(.wide)
    }

    // MARK: - Dismiss

    @MainActor
    func testCloseAfterRotationReturnsToThumbnail() throws {
        launchWithTestPhotos()
        openViewer()
        rotate(to: .landscapeLeft)
        app.buttons["Close"].tap()
        try assertViewerDismissedOntoThumbnail()
    }

    @MainActor
    func testDragToDismissAfterRotationReturnsToThumbnail() throws {
        launchWithTestPhotos()
        openViewer()
        rotate(to: .landscapeRight)
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        let end   = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.95))
        start.press(forDuration: 0.05, thenDragTo: end)
        try assertViewerDismissedOntoThumbnail()
    }

    // MARK: - Overlay

    @MainActor
    func testCloseButtonStaysReachableAfterRotation() throws {
        launchWithTestPhotos()
        openViewer()
        for orientation in [UIDeviceOrientation.landscapeLeft, .landscapeRight, .portrait] {
            rotate(to: orientation)
            let closeButton = app.buttons["Close"]
            let window      = app.windows.firstMatch.frame
            XCTAssertTrue(closeButton.isHittable, "Close not hittable in \(orientation.rawValue)")
            XCTAssertGreaterThanOrEqual(closeButton.frame.width,  44)
            XCTAssertGreaterThanOrEqual(closeButton.frame.height, 44)
            XCTAssertTrue(window.contains(closeButton.frame), "Close outside window in \(orientation.rawValue)")
        }
        rotate(to: .landscapeLeft)
        app.buttons["Close"].tap()
        try assertViewerDismissedOntoThumbnail()
    }

    @MainActor
    func testCloseButtonStaysInsideHorizontalSafeAreaInLandscape() throws {
        launchWithTestPhotos()
        rotate(to: .landscapeLeft)
        // Landscape side insets are symmetric, so one reading covers both landscapes.
        let insets = horizontalSafeArea()
        if UIDevice.current.userInterfaceIdiom == .phone {
            XCTAssertGreaterThan(insets.leading, 0, "Landscape iPhone should report side insets")
        }
        openViewer()
        assertCloseButtonInsideSafeArea(insets, context: "opened in landscapeLeft")
        try assertPhotoFitted(.wide, label: "full-bleed landscapeLeft")
        rotate(to: .landscapeRight)
        assertCloseButtonInsideSafeArea(insets, context: "rotated to landscapeRight")
        try assertPhotoFitted(.wide, label: "full-bleed landscapeRight")
        rotate(to: .portrait)
        rotate(to: .landscapeLeft)
        assertCloseButtonInsideSafeArea(insets, context: "rotated back to landscapeLeft")
        app.buttons["Close"].tap()
        try assertViewerDismissedOntoThumbnail()
    }

    // MARK: - Pager rebuild

    @MainActor
    func testRotationDoesNotFireNavigationOrChangePage() throws {
        launchWithTestPhotos()
        openViewer()
        rotate(to: .landscapeLeft)
        rotate(to: .landscapeRight)
        rotate(to: .portrait)
        XCTAssertTrue(app.staticTexts["1 / 3"].exists)
        app.buttons["Close"].tap()
        try assertViewerDismissedOntoThumbnail()
        XCTAssertEqual(app.staticTexts["navigationCount"].label, "0")
    }

    @MainActor
    func testRotationKeepsSwipedPageWithSingleNavigation() throws {
        launchWithTestPhotos()
        openViewer()
        showPage(of: .tall)
        rotate(to: .landscapeLeft)
        XCTAssertTrue(app.staticTexts["2 / 3"].exists)
        rotate(to: .portrait)
        XCTAssertTrue(app.staticTexts["2 / 3"].exists)
        try assertPhotoFitted(.tall)
        app.buttons["Close"].tap()
        let closeButton = app.buttons["Close"]
        expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: closeButton)
        waitForExpectations(timeout: 3)
        XCTAssertEqual(app.staticTexts["navigationCount"].label, "1")
    }

    // MARK: - Zoom kept across updates

    @MainActor
    func testZoomSurvivesOverlayToggleForDataBackedPhoto() throws {
        launchWithTestPhotos()
        openViewer()
        let centre = app.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        centre.doubleTap()
        waitForAnimations()
        try assertPhotoCoversLetterbox(.wide)
        centre.tap()
        waitForAnimations()
        try assertPhotoCoversLetterbox(.wide)
    }

    // MARK: - Gallery carousel

    @MainActor
    func testGalleryThumbnailIsUncroppedAndAlignedInEveryOrientation() throws {
        launchWithTestPhotos()
        for orientation in [UIDeviceOrientation.portrait, .landscapeLeft, .landscapeRight] {
            rotate(to: orientation)
            try assertGalleryThumbnailUncroppedAndAligned(context: "orientation \(orientation.rawValue)")
            openViewer()
            app.buttons["Close"].tap()
            try assertViewerDismissedOntoThumbnail()
        }
    }

    // MARK: - Helpers

    private func verifyRotation(of shape: TestPhotoShape,
                                through orientations: [UIDeviceOrientation],
                                file: StaticString = #filePath,
                                line: UInt = #line) throws {
        launchWithTestPhotos()
        openViewer()
        showPage(of: shape)
        try assertPhotoFitted(shape, label: "portrait", file: file, line: line)
        for orientation in orientations {
            rotate(to: orientation)
            try assertPhotoFitted(shape, label: "orientation \(orientation.rawValue)", file: file, line: line)
        }
    }

    private func assertCloseButtonInsideSafeArea(_ insets: (leading: CGFloat, trailing: CGFloat),
                                                 context: String) {
        let closeButton = app.buttons["Close"]
        let window      = app.windows.firstMatch.frame
        XCTAssertTrue(closeButton.isHittable, "Close not hittable, \(context)")
        XCTAssertGreaterThanOrEqual(closeButton.frame.minX, window.minX + insets.leading,
                                    "Close under leading inset, \(context)")
        XCTAssertLessThanOrEqual(closeButton.frame.maxX, window.maxX - insets.trailing,
                                 "Close under trailing inset, \(context)")
    }

    private func assertGalleryThumbnailUncroppedAndAligned(context: String) throws {
        let thumbnail = app.buttons["Photo 1"]
        let hint      = app.staticTexts["Tap a photo to open the viewer"]
        let window    = app.windows.firstMatch.frame
        let insets    = horizontalSafeArea()
        // The button's frame is the fitted image, not the carousel cell.
        let cell      = thumbnail.frame

        // The fitted thumbnail is centred in a strip that shares the text's inset on both sides.
        let stripLeading  = hint.frame.minX
        let stripTrailing = window.maxX - insets.trailing - (stripLeading - window.minX - insets.leading)
        XCTAssertGreaterThanOrEqual(stripLeading, window.minX + insets.leading, "Text under leading inset, \(context)")
        XCTAssertGreaterThanOrEqual(cell.minX, stripLeading - 1, "Thumbnail left of text, \(context)")
        XCTAssertLessThanOrEqual(cell.maxX, stripTrailing + 1, "Thumbnail under trailing inset, \(context)")
        XCTAssertEqual(cell.midX, (stripLeading + stripTrailing) / 2, accuracy: 1, "Thumbnail not centred in strip, \(context)")
        XCTAssertLessThanOrEqual(cell.maxY, window.maxY, "Carousel below screen, \(context)")

        let (sampler, _) = try captureSampler(named: "Gallery \(context)")
        let isPhoto: (CGPoint) -> Bool = { point in
            let colour = sampler.color(at: point)
            return colour.red > 0.7 && colour.blue < 0.3
        }
        let columns = stride(from: cell.minX, through: cell.maxX, by: 1).filter { isPhoto(CGPoint(x: $0, y: cell.midY)) }
        let rows    = stride(from: cell.minY, through: cell.maxY, by: 1).filter { isPhoto(CGPoint(x: cell.midX, y: $0)) }
        let width   = try XCTUnwrap(columns.last) - XCTUnwrap(columns.first)
        let height  = try XCTUnwrap(rows.last)    - XCTUnwrap(rows.first)
        XCTAssertEqual(width / height, TestPhotoShape.wide.aspectRatio, accuracy: 0.06,
                       "Thumbnail cropped (\(width)x\(height)), \(context)")
    }

    private func horizontalSafeArea() -> (leading: CGFloat, trailing: CGFloat) {
        let parts = app.staticTexts["horizontalSafeArea"].label.split(separator: ",").compactMap { Double($0) }
        guard parts.count == 2 else { return (0, 0) }
        return (CGFloat(parts[0]), CGFloat(parts[1]))
    }

    private func launchWithTestPhotos() {
        app.launchArguments = ["-UITestPhotos"]
        app.launch()
    }

    private func openViewer() {
        app.buttons["Photo 1"].tap()
        waitForAnimations()
    }

    private func showPage(of shape: TestPhotoShape) {
        for _ in 0..<shape.pageIndex {
            dragToPage(offset: 1)
        }
    }

    // XCUIElement.swipeLeft does not page the TabView in landscape; a pressed drag does.
    private func dragToPage(offset: Int) {
        let startX: CGFloat = offset > 0 ? 0.8 : 0.2
        let endX:   CGFloat = offset > 0 ? 0.1 : 0.9
        let start = app.coordinate(withNormalizedOffset: CGVector(dx: startX, dy: 0.5))
        let end   = app.coordinate(withNormalizedOffset: CGVector(dx: endX,   dy: 0.5))
        start.press(forDuration: 0.05, thenDragTo: end)
        waitForAnimations()
    }

    private func rotate(to orientation: UIDeviceOrientation) {
        XCUIDevice.shared.orientation = orientation
        let window = app.windows.firstMatch
        let hasExpectedShape = NSPredicate { _, _ in
            orientation.isLandscape
                ? window.frame.width > window.frame.height
                : window.frame.height > window.frame.width
        }
        expectation(for: hasExpectedShape, evaluatedWith: nil)
        waitForExpectations(timeout: 3)
        waitForAnimations()
    }

    private func waitForAnimations() {
        Thread.sleep(forTimeInterval: animationSettleTime)
    }

    private func captureSampler(named name: String) throws -> (ScreenshotSampler, CGSize) {
        let windowSize = app.windows.firstMatch.frame.size
        let screenshot = XCUIScreen.main.screenshot()
        let attachment = XCTAttachment(screenshot: screenshot)
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
        let sampler = try XCTUnwrap(ScreenshotSampler(image: screenshot.image, pointSize: windowSize))
        return (sampler, windowSize)
    }

    private func assertPhotoFitted(_ shape: TestPhotoShape,
                                   label: String = "",
                                   file: StaticString = #filePath,
                                   line: UInt = #line) throws {
        let (sampler, windowSize) = try captureSampler(named: "Fitted \(shape) \(label)")
        let rect = shape.fittedRect(in: windowSize)
        let probe = edgeProbeDistance

        XCTAssertGreaterThan(sampler.brightness(at: CGPoint(x: rect.midX, y: rect.midY)), imageThreshold,
                             "Centre not photo [\(label)]", file: file, line: line)

        let insideProbes: [(String, CGPoint)] = [
            ("top",    CGPoint(x: rect.midX, y: rect.minY + probe)),
            ("bottom", CGPoint(x: rect.midX, y: rect.maxY - probe)),
            ("left",   CGPoint(x: rect.minX + probe, y: rect.midY)),
            ("right",  CGPoint(x: rect.maxX - probe, y: rect.midY)),
        ]
        for (edge, point) in insideProbes {
            XCTAssertGreaterThan(sampler.brightness(at: point), imageThreshold,
                                 "Photo \(edge) edge misplaced [\(label)]", file: file, line: line)
        }

        var outsideProbes: [(String, CGPoint)] = []
        if rect.minY > probe * 2 {
            outsideProbes.append(("top",    CGPoint(x: rect.midX, y: rect.minY - probe)))
            outsideProbes.append(("bottom", CGPoint(x: rect.midX, y: rect.maxY + probe)))
        }
        if rect.minX > probe * 2 {
            outsideProbes.append(("left",  CGPoint(x: rect.minX - probe, y: rect.midY)))
            outsideProbes.append(("right", CGPoint(x: rect.maxX + probe, y: rect.midY)))
        }
        for (edge, point) in outsideProbes {
            XCTAssertLessThan(sampler.brightness(at: point), blackThreshold,
                              "\(edge.capitalized) letterbox missing [\(label)]", file: file, line: line)
        }
    }

    private func assertPhotoCoversLetterbox(_ shape: TestPhotoShape) throws {
        let (sampler, windowSize) = try captureSampler(named: "Zoomed \(shape)")
        let rect = shape.fittedRect(in: windowSize)
        let outsideTop = CGPoint(x: rect.midX, y: rect.minY - edgeProbeDistance * 4)
        XCTAssertGreaterThan(sampler.brightness(at: outsideTop), imageThreshold, "Double-tap did not zoom")
    }

    private func assertViewerDismissedOntoThumbnail() throws {
        let closeButton = app.buttons["Close"]
        let isGone = NSPredicate(format: "exists == false")
        expectation(for: isGone, evaluatedWith: closeButton)
        waitForExpectations(timeout: 3)

        let thumbnail = app.buttons["Photo 1"]
        XCTAssertTrue(thumbnail.exists)
        let (sampler, _) = try captureSampler(named: "Dismissed")
        let visibleFrame = thumbnail.frame.intersection(app.windows.firstMatch.frame)
        XCTAssertFalse(visibleFrame.isNull, "Thumbnail off screen")
        let thumbnailCentre = CGPoint(x: visibleFrame.midX, y: visibleFrame.midY)
        let colour = sampler.color(at: thumbnailCentre)
        XCTAssertTrue(colour.red > 0.7 && colour.blue < 0.3,
                      "Wide orange thumbnail not visible after dismiss: \(colour)")
    }
}
