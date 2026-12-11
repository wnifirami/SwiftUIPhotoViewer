import UIKit

struct ScreenshotSampler {
    private let pixels: [UInt8]
    private let pixelWidth: Int
    private let pixelHeight: Int
    private let pointSize: CGSize

    // Redraws into an upright bitmap: landscape screenshots carry an
    // orientation flag rather than rotated pixels.
    init?(image: UIImage, pointSize: CGSize) {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let upright = UIGraphicsImageRenderer(size: pointSize, format: format).image { _ in
            image.draw(in: CGRect(origin: .zero, size: pointSize))
        }
        guard let cgImage = upright.cgImage else { return nil }
        let width  = cgImage.width
        let height = cgImage.height
        var buffer = [UInt8](repeating: 0, count: width * height * 4)
        let drawn: Bool = buffer.withUnsafeMutableBytes { bytes in
            guard let context = CGContext(data: bytes.baseAddress,
                                          width: width,
                                          height: height,
                                          bitsPerComponent: 8,
                                          bytesPerRow: width * 4,
                                          space: CGColorSpaceCreateDeviceRGB(),
                                          bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return false }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        guard drawn else { return nil }
        self.pixels      = buffer
        self.pixelWidth  = width
        self.pixelHeight = height
        self.pointSize   = pointSize
    }

    func brightness(at point: CGPoint) -> Double {
        let color = color(at: point)
        return (color.red + color.green + color.blue) / 3
    }

    func color(at point: CGPoint) -> (red: Double, green: Double, blue: Double) {
        let column = min(max(Int(point.x / pointSize.width  * CGFloat(pixelWidth)),  0), pixelWidth  - 1)
        let row    = min(max(Int(point.y / pointSize.height * CGFloat(pixelHeight)), 0), pixelHeight - 1)
        let offset = (row * pixelWidth + column) * 4
        return (red:   Double(pixels[offset])     / 255,
                green: Double(pixels[offset + 1]) / 255,
                blue:  Double(pixels[offset + 2]) / 255)
    }
}
