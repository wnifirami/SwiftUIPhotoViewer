import CoreGraphics

enum HeroGeometry {

    static let collapsedScale: CGFloat = 0.85

    // scaledToFill in this rect == scaledToFit full-screen, so switching
    // between the two modes at this rect is invisible.
    static func scaledToFitRect(imageSize: CGSize?, in container: CGRect) -> CGRect {
        guard let imageSize, imageSize.width > 0, imageSize.height > 0 else { return container }
        let aspect         = imageSize.width / imageSize.height
        let renderedHeight = min(container.width / aspect, container.height)
        let renderedWidth  = min(container.height * aspect, container.width)
        return CGRect(x: (container.width  - renderedWidth)  / 2,
                      y: (container.height - renderedHeight) / 2,
                      width:  renderedWidth,
                      height: renderedHeight)
    }

    static func aspectFitScale(contentSize: CGSize, in container: CGSize) -> CGFloat {
        guard contentSize.width > 0, contentSize.height > 0 else { return 1 }
        return min(container.width / contentSize.width, container.height / contentSize.height)
    }

    static func centringInset(contentSize: CGSize, in container: CGSize) -> CGSize {
        CGSize(width:  max((container.width  - contentSize.width)  / 2, 0),
               height: max((container.height - contentSize.height) / 2, 0))
    }

    static func isUsableSourceFrame(_ frame: CGRect) -> Bool {
        !frame.isNull && !frame.isInfinite && frame.width > 0 && frame.height > 0
    }

    static func collapsedFrame(from frame: CGRect, scale: CGFloat = collapsedScale) -> CGRect {
        let width  = frame.width  * scale
        let height = frame.height * scale
        return CGRect(x: frame.midX - width / 2,
                      y: frame.midY - height / 2,
                      width:  width,
                      height: height)
    }
}
