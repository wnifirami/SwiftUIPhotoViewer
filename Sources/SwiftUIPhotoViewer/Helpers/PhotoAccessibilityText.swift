import Foundation

enum PhotoAccessibilityText {

    static func position(index: Int, count: Int) -> String {
        "Photo \(index + 1) of \(count)"
    }

    static func label(customLabel: String?, index: Int, count: Int) -> String {
        trimmed(customLabel) ?? position(index: index, count: count)
    }

    static func value(customLabel: String?, index: Int, count: Int) -> String {
        trimmed(customLabel) == nil ? "" : position(index: index, count: count)
    }

    static func announcement(customLabel: String?, index: Int, count: Int) -> String {
        let position = position(index: index, count: count)
        guard let label = trimmed(customLabel) else { return position }
        return "\(label), \(position)"
    }

    private static func trimmed(_ text: String?) -> String? {
        guard let text = text?.trimmingCharacters(in: .whitespacesAndNewlines), !text.isEmpty else { return nil }
        return text
    }
}
