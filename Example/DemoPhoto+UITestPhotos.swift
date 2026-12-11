import UIKit

// Demo assets are all square, which hides aspect-dependent layout bugs, so
// UI tests launch with this argument to get one wide and one tall photo.
extension DemoPhoto {
    static let uiTestPhotosArgument = "-UITestPhotos"

    static var uiTestPhotos: [DemoPhoto] {
        [
            dataBackedPhoto(id: "wide", image: solidImage(size: CGSize(width: 1600, height: 800), color: .systemOrange)),
            DemoPhoto(id: "tall", image: solidImage(size: CGSize(width: 800, height: 1600), color: .systemTeal)),
            DemoPhoto(id: "wide-second", image: solidImage(size: CGSize(width: 1600, height: 800), color: .systemPink)),
        ]
    }

    // Data-backed so the viewer decodes it, as consumers supplying imageData do.
    private static func dataBackedPhoto(id: String, image: UIImage) -> DemoPhoto {
        DemoPhoto(id: id, image: image, imageData: image.pngData())
    }

    private static func solidImage(size: CGSize, color: UIColor) -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: size))
        }
    }
}
