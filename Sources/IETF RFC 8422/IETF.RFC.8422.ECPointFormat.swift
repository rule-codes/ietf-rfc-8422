public import Binary

extension IETF.RFC.`8422` {
    @frozen public struct ECPointFormat: RawRepresentable, Sendable, Hashable {
        public let rawValue: Byte

        public init(rawValue: Byte) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`8422`.ECPointFormat {
    public static let uncompressed = Self(rawValue: Byte(0))
}

extension IETF.RFC.`8422`.ECPointFormat: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(value.rawValue)
    }
}
