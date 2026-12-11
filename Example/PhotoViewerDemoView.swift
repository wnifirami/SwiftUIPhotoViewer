import SwiftUI

struct PhotoViewerDemoView: View {

    @State private var openIndex:          Int?   = nil
    @State private var currentViewerIndex: Int    = 0
    /// Keeps the gallery in sync with the viewer so the carousel is already
    /// scrolled to the right photo when the viewer closes.
    @State private var galleryIndex:       Int    = 0
    /// Frame of the carousel strip in global coordinates.
    @State private var carouselFrame:      CGRect = .zero
    @State private var isLandscape:        Bool   = false
    @State private var navigationCount:    Int    = 0
    @State private var safeAreaInsets:     EdgeInsets = EdgeInsets()

    private let isUITestRun = ProcessInfo.processInfo.arguments.contains(DemoPhoto.uiTestPhotosArgument)

    private let photos: [DemoPhoto] = ProcessInfo.processInfo.arguments.contains(DemoPhoto.uiTestPhotosArgument)
        ? DemoPhoto.uiTestPhotos
        : [
        DemoPhoto("kitchen_modern",
                  title:   "Modern Kitchen",
                  summary: "Clean lines and minimalist design.",
                  credit:  "© Studio Interiors"),
        DemoPhoto("kitchen_classic",
                  title:   "Classic Kitchen",
                  summary: "Timeless cabinetry and warm tones.",
                  credit:  "© Heritage Design Co."),
        DemoPhoto("kitchen_scandi",
                  title:   "Scandinavian Kitchen",
                  summary: "Light wood and functional simplicity.",
                  credit:  "© Nordic Living"),
        DemoPhoto("kitchen_industrial",
                  title:   "Industrial Kitchen",
                  summary: "Exposed steel and raw finishes.",
                  credit:  "© Urban Loft Studio"),
        DemoPhoto("kitchen_empty",
                  title:   "Empty Canvas",
                  summary: "Ready for your vision."),
    ]

    var body: some View {
        ZStack {
            gallery
            if openIndex != nil {
                PhotoViewerView(
                    photos:                photos,
                    openIndex:             $openIndex,
                    sourceFrameForPhotoID: thumbnailFrame(for:),
                    configuration:         viewerConfiguration,
                    currentVisibleIndex:   $currentViewerIndex
                )
                .transition(.identity)
            }
        }
        .onChange(of: currentViewerIndex) { _, newIndex in
            galleryIndex = newIndex
        }
    }

    // MARK: - Gallery

    private var gallery: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                Text("Tap a photo to open the viewer")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)

                carousel
                    .frame(height: isLandscape ? nil : 250)
                    .frame(maxHeight: isLandscape ? .infinity : nil)

                if isUITestRun {
                    UITestStatusView(navigationCount: navigationCount, safeAreaInsets: safeAreaInsets)
                }
            }
            .padding(.horizontal, 16)
            .padding(.top, 12)
            .padding(.bottom, isLandscape ? 12 : 0)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .top)
            .navigationTitle("Photo Viewer")
        }
        .onGeometryChange(for: EdgeInsets.self) { proxy in
            proxy.safeAreaInsets
        } action: { insets in
            safeAreaInsets = insets
        }
        .onGeometryChange(for: Bool.self) { proxy in
            proxy.size.width > proxy.size.height
        } action: { landscape in
            isLandscape = landscape
        }
    }

    private var carousel: some View {
        TabView(selection: $galleryIndex) {
            ForEach(photos.indices, id: \.self) { index in
                thumbnailCell(index)
                    .tag(index)
            }
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .onGeometryChange(for: CGRect.self) { proxy in
            proxy.frame(in: .global)
        } action: { frame in
            carouselFrame = frame
        }
    }

    // MARK: - Thumbnail cell

    private func thumbnailCell(_ index: Int) -> some View {
        Button {
            currentViewerIndex = index
            galleryIndex       = index
            openIndex          = index
        } label: {
            Group {
                if let image = photos[index].image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                } else {
                    Color(.systemGray5)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
            .opacity((openIndex != nil && currentViewerIndex == index) ? 0 : 1)
        }
        .buttonStyle(.plain)
        .accessibilityLabel(photos[index].viewerAccessibilityLabel ?? "Photo \(index + 1)")
        .accessibilityHint("Opens the photo viewer")
    }

    // Thumbnails are fitted inside the carousel, so the hero flies to the
    // fitted image rect rather than the cell. Unknown identifiers return .zero
    // so the viewer fades instead of flying.
    private func thumbnailFrame(for photoID: AnyHashable) -> CGRect {
        guard let photo = photos.first(where: { AnyHashable($0.id) == photoID }) else { return .zero }
        let cell = CGRect(origin: .zero, size: carouselFrame.size)
        return HeroGeometry.scaledToFitRect(imageSize: photo.image?.size, in: cell)
            .offsetBy(dx: carouselFrame.minX, dy: carouselFrame.minY)
    }

    // MARK: - Configuration

    private var viewerConfiguration: PhotoViewerConfiguration {
        var configuration = PhotoViewerConfiguration()
        configuration.titleProvider  = { _, index, total in "\(index + 1) / \(total)" }
        configuration.onNavigate     = { _, index in
            navigationCount += 1
            print("→ photo \(index)")
        }
        configuration.onWillDismiss  = { print("will dismiss") }
        configuration.onDidDismiss   = { print("did dismiss")  }
        return configuration
    }
}

#Preview {
    PhotoViewerDemoView()
}
