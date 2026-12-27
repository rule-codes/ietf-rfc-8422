internal import Binary

extension IETF.RFC.`8422`.Wire {
    struct Reader {
        private var unread: ArraySlice<Byte>

        init(_ bytes: [Byte]) {
            self.unread = bytes[...]
        }
    }
}

extension IETF.RFC.`8422`.Wire.Reader {
    var rest: [Byte] { Array(unread) }

    mutating func byte() throws(IETF.RFC.`8422`.Wire.Error) -> UInt8 {
        guard let byte = unread.popFirst() else { throw .truncated }
        return byte.underlying
    }

    mutating func uint16() throws(IETF.RFC.`8422`.Wire.Error) -> UInt16 {
        let hi = try byte()
        let lo = try byte()
        return (UInt16(hi) << 8) | UInt16(lo)
    }

    mutating func vector8() throws(IETF.RFC.`8422`.Wire.Error) -> [Byte] {
        let count = Int(try byte())
        let vector = unread.prefix(count)
        guard vector.count == count else { throw .truncated }
        unread = unread.dropFirst(count)
        return Array(vector)
    }

    func expectEnd() throws(IETF.RFC.`8422`.Wire.Error) {
        guard unread.isEmpty else { throw .trailingData(unread.count) }
    }
}
