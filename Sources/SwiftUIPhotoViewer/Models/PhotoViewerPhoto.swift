import UIKit

/// A single photo in the viewer. Must be a class (AnyObject) so identity
/// comparisons with === work correctly.
///
/// The viewer tracks photos by identity: if the conforming class is also
/// `Identifiable`, its `id` is used; otherwise `ObjectIdentifier(photo)`.
public protocol PhotoViewerPhoto: AnyObject {
    /// Raw bytes — takes priority over `image` (use for animated GIFs).
    var imageData: Data? { get }
    /// Full-resolution still image.
    var image: UIImage? { get }
    /// Fallback shown when neither `imageData` nor `image` is available.
    var placeholderImage: UIImage? { get }

    var attributedCaptionTitle:   NSAttributedString? { get }
    var attributedCaptionSummary: NSAttributedString? { get }
    var attributedCaptionCredit:  NSAttributedString? { get }

    /// VoiceOver description of the photo. Nil → "Photo X of Y".
    var viewerAccessibilityLabel: String? { get }
}

// All properties are optional — only implement what you need.
public extension PhotoViewerPhoto {
    var imageData: Data?                             { nil }
    var image: UIImage?                              { nil }
    var placeholderImage: UIImage?                   { nil }
    var attributedCaptionTitle:   NSAttributedString? { nil }
    var attributedCaptionSummary: NSAttributedString? { nil }
    var attributedCaptionCredit:  NSAttributedString? { nil }
    var viewerAccessibilityLabel: String?            { nil }
}
