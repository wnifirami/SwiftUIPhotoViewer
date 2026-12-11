import SwiftUI

struct PhotoCaptionView: View {
    let photo: any PhotoViewerPhoto
    let maximumHeight: CGFloat
    var leadingInset:  CGFloat = 0
    var trailingInset: CGFloat = 0

    var body: some View {
        if hasContent {
            ZStack(alignment: .bottom) {
                LinearGradient(
                    colors: [.clear, Color.black.opacity(0.85)],
                    startPoint: .top,
                    endPoint: .bottom)
                VStack(alignment: .leading, spacing: 2) {
                    if let title   = photo.attributedCaptionTitle   { AttributedLabel(title)   }
                    if let summary = photo.attributedCaptionSummary { AttributedLabel(summary) }
                    if let credit  = photo.attributedCaptionCredit  { AttributedLabel(credit)  }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading,  8 + leadingInset)
                .padding(.trailing, 8 + trailingInset)
                .padding(.vertical, 7)
            }
            .frame(maxHeight: maximumHeight)
        }
    }

    private var hasContent: Bool {
        photo.attributedCaptionTitle   != nil ||
        photo.attributedCaptionSummary != nil ||
        photo.attributedCaptionCredit  != nil
    }
}
