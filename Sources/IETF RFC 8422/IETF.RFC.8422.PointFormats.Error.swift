extension IETF.RFC.`8422`.PointFormats {
    @frozen public enum Error: Swift.Error, Equatable {
        case count(_ count: Int)

        case truncated

        case trailingData(_ remaining: Int)
    }
}

extension IETF.RFC.`8422`.PointFormats.Error {
    init(_ error: IETF.RFC.`8422`.Wire.Error) {
        switch error {
        case .truncated: self = .truncated
        case .trailingData(let remaining): self = .trailingData(remaining)
        }
    }
}

extension IETF.RFC.`8422`.PointFormats.Error: Swift.Hashable {}
