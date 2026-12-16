internal import Binary

extension IETF.RFC.`8422`.Wire {
    struct Reader {
        private let bytes: [Byte]

        private(set) var index: Int

        init(_ bytes: [Byte]) {
            self.bytes = bytes
            self.index = 0
        }
    }
}

extension IETF.RFC.`8422`.Wire.Reader {
    var remaining: Int { bytes.count - index }

    var isAtEnd: Bool { index >= bytes.count }

    mutating func byte() throws(IETF.RFC.`8422`.Wire.Error) -> UInt8 {
        guard index < bytes.count else { throw .truncated }
        defer { index += 1 }
        return bytes[index].underlying
    }

    mutating func uint16() throws(IETF.RFC.`8422`.Wire.Error) -> UInt16 {
        let hi = try byte()
        let lo = try byte()
        return (UInt16(hi) << 8) | UInt16(lo)
    }

    mutating func take(_ count: Int) throws(IETF.RFC.`8422`.Wire.Error) -> [Byte] {
        guard remaining >= count else { throw .truncated }
        let slice = bytes[index..<index + count]
        index += count
        return Array(slice)
    }

    mutating func vector8() throws(IETF.RFC.`8422`.Wire.Error) -> [Byte] {
        try take(Int(try byte()))
    }

    mutating func rest() -> [Byte] {
        defer { index = bytes.count }
        return Array(bytes[index...])
    }

    func expectEnd() throws(IETF.RFC.`8422`.Wire.Error) {
        guard isAtEnd else { throw .trailingData(remaining) }
    }
}
