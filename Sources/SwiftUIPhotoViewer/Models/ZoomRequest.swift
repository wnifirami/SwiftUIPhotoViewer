struct ZoomRequest: Equatable {
    let action:   ZoomAction
    let pageKey:  AnyHashable
    let sequence: Int
}
