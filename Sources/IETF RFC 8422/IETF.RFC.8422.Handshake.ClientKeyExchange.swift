public import Binary
public import IETF_RFC_8446

extension IETF.RFC.`8422`.Handshake {
    @frozen public struct ClientKeyExchange: Sendable, Hashable {
        public let point: [Byte]

        public init(point: [Byte]) throws(Error) {
            guard (1...0xFF).contains(point.count) else { throw .pointLength(point.count) }
            self.point = point
        }
    }
}

extension IETF.RFC.`8422`.Handshake.ClientKeyExchange {
    public static let handshakeType = IETF.RFC.`8446`.Handshake.MessageType(rawValue: 16)

    public var message: IETF.RFC.`8446`.Handshake.Message {
        get throws(IETF.RFC.`8446`.Handshake.Message.Error) {
            try IETF.RFC.`8422`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`8422`.Handshake.ClientKeyExchange: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        buffer.append(Byte(UInt8(truncatingIfNeeded: message.point.count)))
        buffer.append(contentsOf: message.point)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        let point: [Byte]
        do throws(IETF.RFC.`8422`.Wire.Error) {
            var reader = IETF.RFC.`8422`.Wire.Reader(Array(bytes))
            point = try reader.vector8()
            try reader.expectEnd()
        } catch {
            switch error {
            case .truncated: throw .truncated
            case .trailingData(let remaining): throw .trailingData(remaining)
            }
        }
        try self.init(point: point)
    }
}
