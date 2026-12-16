extension IETF.RFC.`8422`.Handshake.ClientKeyExchange {
    @frozen public enum Error: Swift.Error, Sendable, Equatable {
        case pointLength(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}
