import SwiftUI

public struct PhotoViewerView: View {

    // MARK: Inputs

    let photos:              [any PhotoViewerPhoto]
    @Binding var openIndex:  Int?
    var sourceFrameResolver: (AnyHashable?, Int) -> CGRect
    var configuration:       PhotoViewerConfiguration = .init()
    @Binding var currentVisibleIndex: Int
    // Built in init, not body: drag frames re-run body but never init.
    let pageIndex: PhotoPageIndex

    // MARK: Environment

    @Environment(\.accessibilityReduceMotion)     private var reducesMotion
    @Environment(\.accessibilityVoiceOverEnabled) private var isVoiceOverEnabled

    // MARK: Private state

    @State private var currentPageKey: AnyHashable?
    @State private var lastKnownIndex: Int

    @State private var bgOpacity:    Double  = 0
    @State private var heroOpacity:  Double
    @State private var showOverlay:  Bool    = false
    @State private var isFramePhase: Bool
    @State private var heroFrame:    CGRect
    @State private var isDragging:   Bool    = false
    @State private var isAtMinZoom:  Bool    = true
    @State private var dragY:        CGFloat = 0
    @State private var containerSize: CGSize = .zero
    @State private var zoomRequest:   ZoomRequest?
    @State private var zoomRequestSequence: Int = 0
    // Decoding in body would hand ZoomableScrollView a new image each update, resetting zoom.
    @State private var decodedImages = DecodedImageCache()

    // MARK: Init

    /// Creates a viewer whose hero transition frames are looked up by photo index.
    public init(photos:              [any PhotoViewerPhoto],
                openIndex:           Binding<Int?>,
                sourceFrameProvider: @escaping (Int) -> CGRect,
                configuration:       PhotoViewerConfiguration = .init(),
                currentVisibleIndex: Binding<Int>) {
        self.init(photos:              photos,
                  openIndex:           openIndex,
                  sourceFrameResolver: { _, index in sourceFrameProvider(index) },
                  configuration:       configuration,
                  currentVisibleIndex: currentVisibleIndex)
    }

    /// Creates a viewer whose hero transition frames are looked up by photo identity.
    ///
    /// The identifier is the photo's `id` when it conforms to `Identifiable`,
    /// otherwise `AnyHashable(ObjectIdentifier(photo))`. Return `.zero` when no
    /// thumbnail is on screen: the viewer then fades and scales instead of flying.
    public init(photos:                [any PhotoViewerPhoto],
                openIndex:             Binding<Int?>,
                sourceFrameForPhotoID: @escaping (AnyHashable) -> CGRect,
                configuration:         PhotoViewerConfiguration = .init(),
                currentVisibleIndex:   Binding<Int>) {
        self.init(photos:              photos,
                  openIndex:           openIndex,
                  sourceFrameResolver: { identifier, _ in identifier.map(sourceFrameForPhotoID) ?? .zero },
                  configuration:       configuration,
                  currentVisibleIndex: currentVisibleIndex)
    }

    init(photos:              [any PhotoViewerPhoto],
         openIndex:           Binding<Int?>,
         sourceFrameResolver: @escaping (AnyHashable?, Int) -> CGRect,
         configuration:       PhotoViewerConfiguration,
         currentVisibleIndex: Binding<Int>) {

        self.photos               = photos
        self._openIndex           = openIndex
        self.sourceFrameResolver  = sourceFrameResolver
        self.configuration        = configuration
        self._currentVisibleIndex = currentVisibleIndex

        let initialIndex = openIndex.wrappedValue ?? 0
        let pageIndex    = PhotoPageIndex(identifiers: photos.map(\.stableIdentifier))
        self.pageIndex   = pageIndex
        _currentPageKey  = State(wrappedValue: pageIndex.key(at: initialIndex))
        _lastKnownIndex  = State(wrappedValue: initialIndex)

        // Seed hero at the thumbnail frame so the very first rendered frame
        // already shows the image at thumbnail position — seamless hand-off.
        let thumbnailFrame = sourceFrameResolver(photos[safe: initialIndex]?.stableIdentifier, initialIndex)
        _heroFrame    = State(wrappedValue: thumbnailFrame)
        _heroOpacity  = State(wrappedValue: HeroGeometry.isUsableSourceFrame(thumbnailFrame) ? 1 : 0)
        _isFramePhase = State(wrappedValue: true)
    }

    // MARK: Body

    public var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black.ignoresSafeArea().opacity(bgOpacity)
                photoContent
                // Always in the tree so safeTop resolves on first render (before the
                // overlay is needed). Glitch-free appearance: just an opacity change.
                HeroOverlayView(
                    photos:               photos,
                    currentIndex:         currentIndex,
                    configuration:        configuration,
                    captionMaximumHeight: geometry.size.height * 0.30,
                    onClose:              close
                )
                .opacity(showOverlay ? 1 : 0)
                .allowsHitTesting(showOverlay)
            }
            .accessibilityElement(children: .contain)
            .accessibilityAddTraits(.isModal)
            .accessibilityAction(.escape) {
                guard !isFramePhase else { return }
                close()
            }
            .onAppear {
                containerSize = geometry.size
                animateIn(in: CGRect(origin: .zero, size: geometry.size))
            }
            .onChange(of: geometry.size) { _, newSize in
                containerSize = newSize
                guard !isFramePhase, !isDragging else { return }
                var noAnim = Transaction()
                noAnim.disablesAnimations = true
                withTransaction(noAnim) {
                    heroFrame = scaledToFitRect(for: currentIndex, in: CGRect(origin: .zero, size: newSize))
                }
            }
            .onChange(of: isVoiceOverEnabled) { _, isEnabled in
                guard isEnabled, !isFramePhase else { return }
                showOverlay = true
            }
        }
        .ignoresSafeArea()
        .statusBar(hidden: true)
        .transition(.identity)
        .simultaneousGesture(panGesture)
    }

    // MARK: - Photo content

    @ViewBuilder
    private var photoContent: some View {
        ZStack {
            // Always in tree so ZoomableScrollView completes its first UIKit
            // layout pass during the frame animation. When isFramePhase flips
            // the image is already painted — no post-animation flash.
            interactivePages
                .opacity((!isFramePhase && !isDragging) ? 1 : 0)
                .allowsHitTesting(!isFramePhase && !isDragging)

            // Frame-animated scaledToFill hero — used for both open and close.
            // Animating heroFrame from thumbnail → scaledToFitRect (open) or
            // scaledToFitRect → thumbnail (close) gives a perfect match with
            // the scaledToFill thumbnail at the start and end of each animation.
            if isFramePhase {
                frameHero
                    .opacity(heroOpacity)
                    .accessibilityHidden(true)
                    .transition(.identity)
            }

            // Drag-to-dismiss hero (scaledToFit, follows finger vertically).
            if isDragging {
                heroImage
                    .offset(y: dragY)
                    .scaleEffect(dragScale, anchor: .center)
                    .accessibilityHidden(true)
                    .transition(.identity)
            }
        }
        .transition(.identity)
    }

    @ViewBuilder
    private var frameHero: some View {
        if let image = image(at: currentIndex) {
            let screen = containerRect
            Image(uiImage: image)
                .resizable()
                .scaledToFill()
                .frame(width: heroFrame.width, height: heroFrame.height)
                .clipped()
                .offset(x: heroFrame.midX - screen.width  / 2,
                        y: heroFrame.midY - screen.height / 2)
        }
    }

    @ViewBuilder
    private var heroImage: some View {
        if let image = image(at: currentIndex) {
            Image(uiImage: image)
                .resizable()
                .scaledToFit()
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .ignoresSafeArea()
        }
    }

    private var interactivePages: some View {
        TabView(selection: selectedPageKey) {
            ForEach(pageIndex.pages) { page in
                let index   = page.index
                let pageKey = page.key
                ZStack {
                    Color.clear
                    if let image = image(at: index) {
                        ZoomableScrollView(
                            image: image,
                            maximumZoomScale: configuration.maximumZoomScaleProvider?(photos[index]) ?? 3.0,
                            isCurrentPage: pageKey == resolvedPageKey,
                            isAtMinimumZoom: zoomBinding(for: pageKey),
                            onSingleTap: {
                                guard !isVoiceOverEnabled else { return }
                                withAnimation(.easeInOut(duration: 0.2)) { showOverlay.toggle() }
                            },
                            onLongPress: { handleLongPress(photos[index]) },
                            zoomRequest: zoomRequest?.pageKey == pageKey ? zoomRequest : nil
                        )
                    }
                }
                // Page content otherwise insets to the safe area, so the photo would
                // fit a smaller rect than the full-screen hero frame it hands off from.
                .ignoresSafeArea()
                .tag(Optional(pageKey))
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        // The paging collection view keeps a stale vertical offset (half the
        // bottom safe-area inset) after rotation; rebuilding it on an aspect flip avoids that.
        .id(PagerLayoutKey(containerSize: containerSize))
        .ignoresSafeArea()
        .accessibilityElement(children: .ignore)
        .accessibilityAddTraits(.isImage)
        .accessibilityLabel(currentAccessibilityLabel)
        .accessibilityValue(currentAccessibilityValue)
        .accessibilityAdjustableAction { direction in
            switch direction {
            case .increment: showAdjacentPhoto(offset: 1)
            case .decrement: showAdjacentPhoto(offset: -1)
            @unknown default: break
            }
        }
        .accessibilityActions {
            if isAtMinZoom {
                Button("Zoom in") { requestZoom(.zoomIn) }
            } else {
                Button("Reset zoom") { requestZoom(.reset) }
            }
            if configuration.longPressHandler != nil, let photo = photos[safe: currentIndex] {
                Button("Photo options") { handleLongPress(photo) }
            }
        }
        .onChange(of: resolvedPageKey) { _, _ in
            let index = currentIndex
            isAtMinZoom         = true
            zoomRequest         = nil
            lastKnownIndex      = index
            currentVisibleIndex = index
            if let photo = photos[safe: index] { configuration.onNavigate?(photo, index) }
        }
        .onChange(of: currentIndex) { _, newIndex in
            lastKnownIndex      = newIndex
            currentVisibleIndex = newIndex
        }
        .onChange(of: pageIndex) { _, newPageIndex in
            if currentPageKey != resolvedPageKey { currentPageKey = resolvedPageKey }
            decodedImages.removeAll(except: Set(newPageIndex.pages.map(\.key)))
        }
    }

    // MARK: - Accessibility

    private var currentAccessibilityLabel: String {
        PhotoAccessibilityText.label(customLabel: photos[safe: currentIndex]?.viewerAccessibilityLabel,
                                     index: currentIndex,
                                     count: photos.count)
    }

    private var currentAccessibilityValue: String {
        PhotoAccessibilityText.value(customLabel: photos[safe: currentIndex]?.viewerAccessibilityLabel,
                                     index: currentIndex,
                                     count: photos.count)
    }

    private func showAdjacentPhoto(offset: Int) {
        guard let targetIndex = PhotoIndexResolver.adjacentIndex(from: currentIndex, offset: offset, count: pageIndex.count),
              let targetKey   = pageIndex.key(at: targetIndex) else { return }
        currentPageKey = targetKey
        let announcement = PhotoAccessibilityText.announcement(
            customLabel: photos[safe: targetIndex]?.viewerAccessibilityLabel,
            index: targetIndex,
            count: photos.count)
        AccessibilityNotification.Announcement(announcement).post()
    }

    private func requestZoom(_ action: ZoomAction) {
        guard let resolvedPageKey else { return }
        zoomRequestSequence += 1
        zoomRequest = ZoomRequest(action: action, pageKey: resolvedPageKey, sequence: zoomRequestSequence)
    }

    // MARK: - Open animation

    private func animateIn(in screen: CGRect) {
        let thumbnailFrame = sourceFrame(at: currentIndex)
        let targetFrame    = scaledToFitRect(for: currentIndex, in: screen)
        let hasSourceFrame = HeroGeometry.isUsableSourceFrame(thumbnailFrame)
        let startFrame: CGRect
        if reducesMotion {
            startFrame = targetFrame
        } else if hasSourceFrame {
            startFrame = thumbnailFrame
        } else {
            startFrame = HeroGeometry.collapsedFrame(from: targetFrame)
        }
        let startOpacity: Double = (hasSourceFrame && !reducesMotion) ? 1 : 0

        // Pin to thumbnail instantly so the first rendered frame already has the
        // correct starting position (guards against onAppear firing before @State
        // init values commit on some iOS versions).
        var noAnim = Transaction()
        noAnim.disablesAnimations = true
        withTransaction(noAnim) {
            heroFrame    = startFrame
            heroOpacity  = startOpacity
            bgOpacity    = 0
            isFramePhase = true
            isDragging   = false
        }

        // Expand from thumbnail frame to the natural scaledToFit render rect.
        // Using the animation's completion callback (iOS 17+) so the interactive
        // phase is revealed only after the spring fully settles.
        withAnimation(heroAnimation) {
            heroFrame   = targetFrame
            heroOpacity = 1
            bgOpacity   = 1
        } completion: {
            var noAnim = Transaction()
            noAnim.disablesAnimations = true
            withTransaction(noAnim) {
                // Seamless switch: scaledToFill in scaledToFitRect == scaledToFit
                // full-screen, so interactivePages appears with no visible jump.
                isFramePhase = false
            }
            withAnimation(.easeInOut(duration: 0.2)) {
                showOverlay = true
            }
        }
    }

    // MARK: - Close

    private func close() {
        configuration.onWillDismiss?()
        showOverlay = false

        let screen     = containerRect
        // Start at the scaledToFit render rect so the switch from the interactive
        // scaledToFit viewer → scaledToFill frameHero is invisible (same pixels).
        let startFrame = scaledToFitRect(for: currentIndex, in: screen)

        var noAnim = Transaction()
        noAnim.disablesAnimations = true
        withTransaction(noAnim) {
            isFramePhase = true
            isDragging   = false
            dragY        = 0
            heroFrame    = startFrame
            heroOpacity  = 1
        }

        animateOut(from: startFrame)
    }

    // Source frame is re-queried at dismiss time: the photo list or the
    // thumbnail layout may have changed while the viewer was open.
    private func animateOut(from startFrame: CGRect) {
        let thumbnailFrame = sourceFrame(at: currentIndex)
        let completionDelay: Double

        if reducesMotion {
            withAnimation(heroAnimation) {
                heroOpacity = 0
                bgOpacity   = 0
            }
            completionDelay = 0.22
        } else if HeroGeometry.isUsableSourceFrame(thumbnailFrame) {
            withAnimation(heroAnimation) {
                heroFrame = thumbnailFrame
                bgOpacity = 0
            }
            completionDelay = 0.48
        } else {
            withAnimation(heroAnimation) {
                heroFrame   = HeroGeometry.collapsedFrame(from: startFrame)
                heroOpacity = 0
                bgOpacity   = 0
            }
            completionDelay = 0.48
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + completionDelay) {
            openIndex = nil
            configuration.onDidDismiss?()
        }
    }

    // MARK: - Pan-to-dismiss

    private var panGesture: some Gesture {
        DragGesture(minimumDistance: 12)
            .onChanged { value in
                guard !isFramePhase, isAtMinZoom else { return }
                guard abs(value.translation.height) > abs(value.translation.width) * 1.5 else { return }
                if !isDragging { isDragging = true }
                dragY = value.translation.height
                bgOpacity = 1 - dragProgress * 0.9
            }
            .onEnded { value in
                guard isDragging else { return }
                guard isAtMinZoom else { snapBack(); return }
                let threshold = containerSize.height * 50 / 667
                let past = abs(value.translation.height)             > threshold
                        || abs(value.predictedEndTranslation.height) > threshold * 2
                past ? flyOff() : snapBack()
            }
    }

    private func snapBack() {
        withAnimation(.spring(response: 0.3, dampingFraction: 0.82)) {
            dragY = 0; bgOpacity = 1
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.32) {
            isDragging = false
        }
    }

    private func flyOff() {
        configuration.onWillDismiss?()
        showOverlay = false

        let capturedDragY = dragY
        let capturedScale = dragScale
        let screen        = containerRect
        let fitRect       = scaledToFitRect(for: currentIndex, in: screen)

        // Place frameHero at the position the drag hero occupied so the
        // switch from scaledToFit drag hero → scaledToFill frameHero is seamless.
        let scaledWidth  = fitRect.width  * capturedScale
        let scaledHeight = fitRect.height * capturedScale
        let startFrame = CGRect(
            x: screen.width  / 2 - scaledWidth  / 2,
            y: screen.height / 2 + capturedDragY - scaledHeight / 2,
            width:  scaledWidth,
            height: scaledHeight
        )

        var noAnim = Transaction()
        noAnim.disablesAnimations = true
        withTransaction(noAnim) {
            isFramePhase = true
            heroFrame    = startFrame
            heroOpacity  = 1
            isDragging   = false
            dragY        = 0
        }

        animateOut(from: startFrame)
    }

    // MARK: - Helpers

    private var containerRect: CGRect { CGRect(origin: .zero, size: containerSize) }

    // Resolved on read so a removed current photo never leaves the selection
    // pointing at a missing page, even for the render before onChange runs.
    private var resolvedPageKey: AnyHashable? {
        pageIndex.resolvedKey(for: currentPageKey, fallbackIndex: lastKnownIndex)
    }

    private var selectedPageKey: Binding<AnyHashable?> {
        Binding(
            get: { resolvedPageKey },
            set: { currentPageKey = $0 }
        )
    }

    private var currentIndex: Int {
        pageIndex.index(of: currentPageKey, fallbackIndex: lastKnownIndex)
    }

    private var heroAnimation: Animation {
        reducesMotion ? .easeInOut(duration: 0.2) : .spring(response: 0.42, dampingFraction: 0.92)
    }

    private var dragProgress: CGFloat {
        min(abs(dragY) / max(containerSize.height / 2, 1), 1)
    }

    private var dragScale: CGFloat { 1 - dragProgress * 0.08 }

    private func sourceFrame(at index: Int) -> CGRect {
        sourceFrameResolver(photos[safe: index]?.stableIdentifier, index)
    }

    private func scaledToFitRect(for index: Int, in screen: CGRect) -> CGRect {
        HeroGeometry.scaledToFitRect(imageSize: image(at: index)?.size, in: screen)
    }

    private func image(at index: Int) -> UIImage? {
        guard let photo = photos[safe: index] else { return nil }
        if let data = photo.imageData,
           let decoded = decodedImages.image(for: pageIndex.key(at: index) ?? AnyHashable(index), data: data) {
            return decoded
        }
        return photo.image ?? photo.placeholderImage
    }

    private func zoomBinding(for pageKey: AnyHashable) -> Binding<Bool> {
        Binding(
            get: { pageKey == resolvedPageKey ? isAtMinZoom : true },
            set: { if pageKey == resolvedPageKey { isAtMinZoom = $0 } }
        )
    }

    private func handleLongPress(_ photo: any PhotoViewerPhoto) {
        let handled = configuration.longPressHandler?(photo) ?? false
        if !handled, let image = photo.image { UIPasteboard.general.image = image }
    }
}
