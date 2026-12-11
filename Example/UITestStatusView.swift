import SwiftUI

// Exposes state that UI tests cannot read from pixels; only shown under -UITestPhotos.
struct UITestStatusView: View {
    let navigationCount: Int
    let safeAreaInsets: EdgeInsets

    var body: some View {
        VStack(alignment: .leading) {
            Text("\(navigationCount)")
                .accessibilityIdentifier("navigationCount")
            Text("\(Int(safeAreaInsets.leading)),\(Int(safeAreaInsets.trailing))")
                .accessibilityIdentifier("horizontalSafeArea")
        }
        .font(.caption2)
        .padding(.horizontal, 16)
    }
}
