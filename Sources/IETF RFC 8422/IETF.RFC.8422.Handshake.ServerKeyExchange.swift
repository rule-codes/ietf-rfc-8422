public import Binary
public import IETF_RFC_5246
public import IETF_RFC_8446

extension IETF.RFC.`8422`.Handshake {
    @frozen public struct ServerKeyExchange: Sendable, Hashable {
        public let params: IETF.RFC.`8422`.ServerECDHParams

        public let signed: IETF.RFC.`5246`.DigitallySigned

        public init(params: IETF.RFC.`8422`.ServerECDHParams, signed: IETF.RFC.`5246`.DigitallySigned) {
            self.params = params
            self.signed = signed
        }
    }
}

extension IETF.RFC.`8422`.Handshake.ServerKeyExchange {
    public static let handshakeType = IETF.RFC.`8446`.Handshake.MessageType(rawValue: 12)

    public static func signedContent(
        clientRandom: IETF.RFC.`5246`.Random,
        serverRandom: IETF.RFC.`5246`.Random,
        params: IETF.RFC.`8422`.ServerECDHParams
    ) -> [Byte] {
        var content: [Byte] = []
        content.reserveCapacity(2 * IETF.RFC.`5246`.Random.count + 4 + params.point.count)
        content.append(contentsOf: clientRandom.bytes)
        content.append(contentsOf: serverRandom.bytes)
        params.serialize(into: &content)
        return content
    }

    public func signedContent(
        clientRandom: IETF.RFC.`5246`.Random,
        serverRandom: IETF.RFC.`5246`.Random
    ) -> [Byte] {
        Self.signedContent(clientRandom: clientRandom, serverRandom: serverRandom, params: params)
    }

    public var message: IETF.RFC.`8446`.Handshake.Message {
        get throws(IETF.RFC.`8446`.Handshake.Message.Error) {
            try IETF.RFC.`8422`.Handshake.message(Self.handshakeType, self)
        }
    }
}

extension IETF.RFC.`8422`.Handshake.ServerKeyExchange: Binary.Serializable {
    public static func serialize<Buffer: RangeReplaceableCollection>(
        _ message: borrowing Self,
        into buffer: inout Buffer
    ) where Buffer.Element == Byte {
        message.params.serialize(into: &buffer)
        message.signed.serialize(into: &buffer)
    }

    public init<Bytes: Swift.Collection>(binary bytes: Bytes) throws(Error)
    where Bytes.Element == Byte {
        var reader = IETF.RFC.`8422`.Wire.Reader(Array(bytes))
        let params: IETF.RFC.`8422`.ServerECDHParams
        do throws(IETF.RFC.`8422`.ServerECDHParams.Error) {
            params = try IETF.RFC.`8422`.ServerECDHParams(reading: &reader)
        } catch {
            throw .params(error)
        }
        let signed: IETF.RFC.`5246`.DigitallySigned
        do throws(IETF.RFC.`5246`.DigitallySigned.Error) {
            signed = try IETF.RFC.`5246`.DigitallySigned(binary: reader.rest())
        } catch {
            throw .signed(error)
        }
        self.init(params: params, signed: signed)
    }
}
