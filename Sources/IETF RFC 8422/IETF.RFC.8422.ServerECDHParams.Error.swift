extension IETF.RFC.`8422`.ServerECDHParams {
    @frozen public enum Error: Swift.Error, Equatable {
        case curveType(IETF.RFC.`8422`.ECCurveType)

        case pointLength(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`8422`.ServerECDHParams.Error {
    init(_ error: IETF.RFC.`8422`.Wire.Error) {
        switch error {
        case .truncated: self = .truncated
        case .trailingData(let remaining): self = .trailingData(remaining)
        }
    }
}

extension IETF.RFC.`8422`.ServerECDHParams.Error: Swift.Hashable {}
