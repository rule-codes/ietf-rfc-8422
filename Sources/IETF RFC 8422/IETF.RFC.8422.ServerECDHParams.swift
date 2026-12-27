public import Binary
public import IETF_RFC_9846

extension IETF.RFC.`8422` {
    @frozen public struct ServerECDHParams: Hashable {
        public let namedCurve: IETF.RFC.`9846`.Extension.NamedGroup

        public let point: [Byte]

        public init(namedCurve: IETF.RFC.`9846`.Extension.NamedGroup, point: [Byte]) throws(Error) {
            guard (1...0xFF).contains(point.count) else { throw .pointLength(point.count) }
            self.namedCurve = namedCurve
            self.point = point
        }
    }
}

extension IETF.RFC.`8422`.ServerECDHParams {
    init(reading reader: inout IETF.RFC.`8422`.Wire.Reader) throws(Error) {
        let curveType: IETF.RFC.`8422`.ECCurveType
        do throws(IETF.RFC.`8422`.Wire.Error) {
            curveType = IETF.RFC.`8422`.ECCurveType(rawValue: Byte(try reader.byte()))
        } catch {
            throw Error(error)
        }
        guard curveType == .namedCurve else { throw .curveType(curveType) }
        let curve: UInt16
        let point: [Byte]
        do throws(IETF.RFC.`8422`.Wire.Error) {
            curve = try reader.uint16()
            point = try reader.vector8()
        } catch {
            throw Error(error)
        }
        try self.init(namedCurve: IETF.RFC.`9846`.Extension.NamedGroup(rawValue: curve), point: point)
    }
}

extension IETF.RFC.`8422`.ServerECDHParams: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ params: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        IETF.RFC.`8422`.ECCurveType.namedCurve.serialize(into: &buffer)
        params.namedCurve.serialize(into: &buffer)
        buffer.append(Byte(UInt8(truncatingIfNeeded: params.point.count)))
        buffer.append(contentsOf: params.point)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`8422`.Wire.Reader(Array(bytes))
        try self.init(reading: &reader)
        do throws(IETF.RFC.`8422`.Wire.Error) {
            try reader.expectEnd()
        } catch {
            throw Error(error)
        }
    }
}
