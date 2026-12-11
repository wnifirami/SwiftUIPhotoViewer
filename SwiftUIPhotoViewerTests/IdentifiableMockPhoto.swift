import UIKit
@testable import SwiftUIPhotoViewer

final class IdentifiableMockPhoto: PhotoViewerPhoto, Identifiable {
    let id: String
    let viewerAccessibilityLabel: String?

    init(id: String, viewerAccessibilityLabel: String? = nil) {
        self.id = id
        self.viewerAccessibilityLabel = viewerAccessibilityLabel
    }
}
