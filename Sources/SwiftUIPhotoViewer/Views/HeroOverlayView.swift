import SwiftUI

/// Top nav bar + bottom caption used by PhotoViewerView.
struct HeroOverlayView: View {
    let photos:        [any PhotoViewerPhoto]
    let currentIndex:  Int
    let configuration: PhotoViewerConfiguration
    let captionMaximumHeight: CGFloat
    let onClose:       () -> Void

    @Environment(\.layoutDirection) private var layoutDirection

    var body: some View {
        VStack(spacing: 0) {
            topBar
            Spacer()
            bottomCaption
        }
        .ignoresSafeArea()
    }

    // MARK: Top bar

    private var topBar: some View {
        HStack(alignment: .center) {
            closeButton
            Spacer()
            titleLabel
            Spacer()
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.leading,  12 + safeLeading)
        .padding(.trailing, 12 + safeTrailing)
        .padding(.top, safeTop + 4)
        .padding(.bottom, 12)
        .background(
            LinearGradient(colors: [Color.black.opacity(0.55), .clear],
                           startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
        )
    }

    private var closeButton: some View {
        Button(action: onClose) {
            Image(systemName: "xmark")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 34, height: 34)
                .background(Color.black.opacity(0.45))
                .clipShape(Circle())
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        // Negative padding keeps the 34pt visual layout while the hit target stays 44pt.
        .padding(.horizontal, -5)
        .accessibilityLabel("Close")
    }

    private var titleLabel: some View {
        Group {
            if let photo = photos[safe: currentIndex] {
                let text = configuration.titleProvider?(photo, currentIndex, photos.count)
                    ?? "\(currentIndex + 1) of \(photos.count)"
                Text(text)
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.white)
            }
        }
    }

    // MARK: Bottom caption

    @ViewBuilder
    private var bottomCaption: some View {
        if let photo = photos[safe: currentIndex] {
            if let custom = configuration.captionViewProvider?(photo) {
                custom
                    .padding(.leading,  safeLeading)
                    .padding(.trailing, safeTrailing)
            } else {
                PhotoCaptionView(photo: photo,
                                 maximumHeight: captionMaximumHeight,
                                 leadingInset: safeLeading,
                                 trailingInset: safeTrailing)
                    .padding(.bottom, safeBottom)
            }
        }
    }

    // MARK: Safe area

    // The overlay ignores the safe area so its gradients run edge to edge;
    // the window's insets then place the controls clear of the notch and home indicator.
    private var windowSafeAreaInsets: UIEdgeInsets? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .first?.windows.first(where: \.isKeyWindow)?
            .safeAreaInsets
    }

    private var safeTop:      CGFloat { windowSafeAreaInsets?.top    ?? 47 }
    private var safeBottom:   CGFloat { windowSafeAreaInsets?.bottom ?? 34 }
    private var safeLeading: CGFloat {
        (layoutDirection == .leftToRight ? windowSafeAreaInsets?.left : windowSafeAreaInsets?.right) ?? 0
    }

    private var safeTrailing: CGFloat {
        (layoutDirection == .leftToRight ? windowSafeAreaInsets?.right : windowSafeAreaInsets?.left) ?? 0
    }
}
