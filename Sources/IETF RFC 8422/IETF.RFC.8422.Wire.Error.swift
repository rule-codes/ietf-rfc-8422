extension IETF.RFC.`8422`.Wire {
    enum Error: Swift.Error, Sendable, Equatable {
        case truncated

        case trailingData(_ remaining: Int)
    }
}
