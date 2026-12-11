import Foundation

extension PhotoViewerPhoto {
    var stableIdentifier: AnyHashable {
        if let identifiable = self as? any Identifiable {
            return Self.hashableIdentifier(of: identifiable)
        }
        return AnyHashable(ObjectIdentifier(self))
    }

    // Generic parameter opens the existential so `id` resolves to the
    // conformer's own witness, not the AnyObject default.
    private static func hashableIdentifier<Value: Identifiable>(of value: Value) -> AnyHashable {
        AnyHashable(value.id)
    }
}
