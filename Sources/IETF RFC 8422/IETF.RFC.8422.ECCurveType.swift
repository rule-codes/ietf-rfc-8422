public import Binary

extension IETF.RFC.`8422` {
    @frozen public struct ECCurveType: RawRepresentable, Sendable, Hashable {
        public let rawValue: Byte

        public init(rawValue: Byte) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8422`.ECCurveType {
    public static let namedCurve = Self(rawValue: Byte(3))
}

extension IETF.RFC.`8422`.ECCurveType: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(value.rawValue)
    }
}
