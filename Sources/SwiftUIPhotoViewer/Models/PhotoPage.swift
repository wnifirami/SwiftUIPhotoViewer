struct PhotoPage: Identifiable {
    let key:   AnyHashable
    let index: Int

    var id: AnyHashable { key }
}
