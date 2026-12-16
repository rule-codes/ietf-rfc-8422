public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`8422` {
    @frozen public struct PointFormats: Sendable, Hashable {
        public let formats: [ECPointFormat]

        public init(formats: [ECPointFormat]) throws(Error) {
            guard (1...0xFF).contains(formats.count) else { throw .count(formats.count) }
            self.formats = formats
        }

        init(__unchecked: Void, formats: [ECPointFormat]) {
            self.formats = formats
        }
    }
}

extension IETF.RFC.`8422`.PointFormats {
    public static let extensionType = IETF.RFC.`8446`.ExtensionType(rawValue: 11)

    public static let uncompressed = Self(__unchecked: (), formats: [.uncompressed])

    public var extensionData: IETF.RFC.`8446`.Extension.Data {
        get throws(IETF.RFC.`8446`.Extension.Data.Error) {
            try IETF.RFC.`8446`.Extension.Data(type: Self.extensionType, data: bytes)
        }
    }
}

extension IETF.RFC.`8422`.PointFormats: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ value: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: value.formats.count)))
        for format in value.formats {
            format.serialize(into: &buffer)
        }
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let list: [Byte]
        do throws(IETF.RFC.`8422`.Wire.Error) {
            var reader = IETF.RFC.`8422`.Wire.Reader(Array(bytes))
            list = try reader.vector8()
            try reader.expectEnd()
        } catch {
            throw Error(error)
        }
        try self.init(formats: list.map { IETF.RFC.`8422`.ECPointFormat(rawValue: $0) })
    }
}
