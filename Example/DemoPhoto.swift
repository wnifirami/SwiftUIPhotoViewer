import UIKit

final class DemoPhoto: PhotoViewerPhoto, Identifiable {
    let id:                       String
    let image:                    UIImage?
    let imageData:                Data?
    let attributedCaptionTitle:   NSAttributedString?
    let attributedCaptionSummary: NSAttributedString?
    let attributedCaptionCredit:  NSAttributedString?
    let viewerAccessibilityLabel: String?

    init(_ assetName: String,
         title:   String? = nil,
         summary: String? = nil,
         credit:  String? = nil) {
        self.id    = assetName
        self.image = UIImage(named: assetName)
        self.imageData = nil
        self.attributedCaptionTitle   = title.map   { Self.attributed($0, size: 15, weight: .bold)    }
        self.attributedCaptionSummary = summary.map { Self.attributed($0, size: 13, weight: .regular) }
        self.attributedCaptionCredit  = credit.map  { Self.attributed($0, size: 11, weight: .light, color: .lightGray) }
        self.viewerAccessibilityLabel = title
    }

    init(id: String, image: UIImage, imageData: Data? = nil) {
        self.id        = id
        self.image     = image
        self.imageData = imageData
        self.attributedCaptionTitle   = nil
        self.attributedCaptionSummary = nil
        self.attributedCaptionCredit  = nil
        self.viewerAccessibilityLabel = nil
    }

    private static func attributed(_ text: String,
                                    size: CGFloat,
                                    weight: UIFont.Weight,
                                    color: UIColor = .white) -> NSAttributedString {
        NSAttributedString(string: text, attributes: [
            .foregroundColor: color,
            .font: UIFont.systemFont(ofSize: size, weight: weight)
        ])
    }
}
