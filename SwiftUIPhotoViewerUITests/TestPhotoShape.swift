import CoreGraphics

enum TestPhotoShape {
    case wide
    case tall
    case square

    var aspectRatio: CGFloat {
        switch self {
        case .wide:   return 2
        case .tall:   return 0.5
        case .square: return 1
        }
    }

    // Matches the order of DemoPhoto.uiTestPhotos.
    var pageIndex: Int {
        switch self {
        case .wide, .square: return 0
        case .tall:          return 1
        }
    }

    func fittedRect(in container: CGSize) -> CGRect {
        let width  = min(container.width, container.height * aspectRatio)
        let height = width / aspectRatio
        return CGRect(x: (container.width - width) / 2,
                      y: (container.height - height) / 2,
                      width: width,
                      height: height)
    }
}
