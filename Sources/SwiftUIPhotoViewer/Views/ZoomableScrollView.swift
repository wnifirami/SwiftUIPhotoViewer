import SwiftUI
import UIKit

struct ZoomableScrollView: UIViewRepresentable {
    let image: UIImage
    var maximumZoomScale: CGFloat = 3.0
    var isCurrentPage: Bool = true
    @Binding var isAtMinimumZoom: Bool
    var onSingleTap: (() -> Void)?
    var onLongPress: (() -> Void)?
    var zoomRequest: ZoomRequest?

    func makeCoordinator() -> Coordinator { Coordinator(self) }

    func makeUIView(context: Context) -> ZoomScrollView {
        let scrollView = ZoomScrollView()
        scrollView.backgroundColor = .clear
        scrollView.showsVerticalScrollIndicator   = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.bouncesZoom    = true
        scrollView.decelerationRate = .fast
        scrollView.delegate = context.coordinator
        scrollView.contentInsetAdjustmentBehavior = .never

        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.isUserInteractionEnabled = true
        scrollView.addSubview(imageView)
        context.coordinator.imageView  = imageView
        context.coordinator.scrollView = scrollView

        let doubleTap = UITapGestureRecognizer(target: context.coordinator,
                                               action: #selector(Coordinator.handleDoubleTap(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
        context.coordinator.doubleTapGestureRecognizer = doubleTap

        let singleTap = UITapGestureRecognizer(target: context.coordinator,
                                               action: #selector(Coordinator.handleSingleTap(_:)))
        singleTap.require(toFail: doubleTap)
        scrollView.addGestureRecognizer(singleTap)

        let longPress = UILongPressGestureRecognizer(target: context.coordinator,
                                                     action: #selector(Coordinator.handleLongPress(_:)))
        scrollView.addGestureRecognizer(longPress)

        scrollView.onBoundsChange = { [weak c = context.coordinator] in c?.resetZoom() }
        return scrollView
    }

    func updateUIView(_ scrollView: ZoomScrollView, context: Context) {
        context.coordinator.parent = self
        scrollView.maximumZoomScale = maximumZoomScale
        guard let imageView = context.coordinator.imageView else { return }
        if imageView.image !== image {
            imageView.image = image
            context.coordinator.resetZoom()
        }
        // Off-screen pages keep their UIScrollView alive in TabView; a stale zoom
        // would reopen the drag-to-dismiss gate when the user swipes back.
        if !isCurrentPage, scrollView.zoomScale > scrollView.minimumZoomScale + 0.01 {
            context.coordinator.resetZoom()
        }
        if let zoomRequest, zoomRequest.sequence != context.coordinator.lastHandledZoomSequence {
            context.coordinator.lastHandledZoomSequence = zoomRequest.sequence
            context.coordinator.perform(zoomRequest.action)
        }
    }

    // MARK: - Coordinator

    final class Coordinator: NSObject, UIScrollViewDelegate {
        var parent: ZoomableScrollView
        weak var scrollView: ZoomScrollView?
        weak var imageView:  UIImageView?
        weak var doubleTapGestureRecognizer: UITapGestureRecognizer?
        var lastHandledZoomSequence: Int?

        // A recreated page must not replay a request issued before it existed.
        init(_ parent: ZoomableScrollView) {
            self.parent = parent
            self.lastHandledZoomSequence = parent.zoomRequest?.sequence
        }

        func resetZoom() {
            guard let scrollView, let imageView, let image = imageView.image else { return }
            let bounds = scrollView.bounds.size
            guard bounds.width > 0, bounds.height > 0,
                  image.size.width > 0, image.size.height > 0 else { return }

            let minimumScale = HeroGeometry.aspectFitScale(contentSize: image.size, in: bounds)
            // Return to identity first: setting frame on a scaled view resizes its
            // bounds by the inverse scale, leaving the image oversized after rotation.
            scrollView.minimumZoomScale = 1
            scrollView.maximumZoomScale = 1
            scrollView.zoomScale        = 1
            imageView.frame        = CGRect(origin: .zero, size: image.size)
            scrollView.contentSize = image.size
            scrollView.minimumZoomScale = minimumScale
            scrollView.maximumZoomScale = max(minimumScale, parent.maximumZoomScale)
            scrollView.zoomScale        = minimumScale
            centre(imageView, in: scrollView)
            // Insets alone keep the scroll position of the zoomed or resized state.
            let inset = HeroGeometry.centringInset(contentSize: scrollView.contentSize, in: bounds)
            scrollView.contentOffset = CGPoint(x: -inset.width, y: -inset.height)
            publishMinimumZoom(scrollView)
        }

        func perform(_ action: ZoomAction) {
            guard let scrollView else { return }
            switch action {
            case .zoomIn:
                let targetScale = min(scrollView.minimumZoomScale * 2, scrollView.maximumZoomScale)
                scrollView.setZoomScale(targetScale, animated: true)
            case .reset:
                scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            }
        }

        private func centre(_ imageView: UIImageView, in scrollView: UIScrollView) {
            let inset = HeroGeometry.centringInset(contentSize: scrollView.contentSize, in: scrollView.bounds.size)
            scrollView.contentInset = UIEdgeInsets(top:    inset.height,
                                                   left:   inset.width,
                                                   bottom: inset.height,
                                                   right:  inset.width)
        }

        private func publishMinimumZoom(_ scrollView: UIScrollView) {
            let atMinimum = scrollView.zoomScale <= scrollView.minimumZoomScale + 0.01
            guard atMinimum != parent.isAtMinimumZoom else { return }
            DispatchQueue.main.async { self.parent.isAtMinimumZoom = atMinimum }
        }

        func viewForZooming(in scrollView: UIScrollView) -> UIView? { imageView }

        func scrollViewDidZoom(_ scrollView: UIScrollView) {
            if let imageView { centre(imageView, in: scrollView) }
            publishMinimumZoom(scrollView)
        }

        func scrollViewDidEndZooming(_ scrollView: UIScrollView, with view: UIView?, atScale scale: CGFloat) {
            publishMinimumZoom(scrollView)
        }

        @objc func handleDoubleTap(_ gestureRecognizer: UITapGestureRecognizer) {
            guard let scrollView else { return }
            if scrollView.zoomScale > scrollView.minimumZoomScale {
                scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
            } else {
                let point = gestureRecognizer.location(in: imageView)
                scrollView.zoom(to: CGRect(x: point.x - 100, y: point.y - 100, width: 200, height: 200),
                                animated: true)
            }
        }

        @objc func handleSingleTap(_ gestureRecognizer: UITapGestureRecognizer) {
            parent.onSingleTap?()
        }

        @objc func handleLongPress(_ gestureRecognizer: UILongPressGestureRecognizer) {
            guard gestureRecognizer.state == .began else { return }
            parent.onLongPress?()
        }
    }
}
