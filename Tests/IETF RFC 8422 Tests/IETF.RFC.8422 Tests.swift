import Binary
import IETF_RFC_5246
import IETF_RFC_9846
import Standard_Library_Extensions_Test_Support
import Testing

@testable import IETF_RFC_8422

enum `IETF.RFC.8422 Tests` {}

extension `IETF.RFC.8422 Tests` {
    static let point: [Byte] = (1...32).map { Byte(UInt8($0)) }

    @Suite
    struct `ServerKeyExchange` {
        @Test
        func `Params are named_curve, the group, then the point`() throws {
            let params = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: `IETF.RFC.8422 Tests`.point)
            #expect(params.bytes == [Byte(3), Byte(0x00), Byte(0x1D), Byte(32)] + `IETF.RFC.8422 Tests`.point)
            #expect(try IETF.RFC.`8422`.ServerECDHParams(binary: params.bytes) == params)
        }

        @Test
        func `The message round trips and signs randoms then params`() throws {
            let params = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .secp256r1, point: [Byte(4)] + `IETF.RFC.8422 Tests`.point)
            let signed = try IETF.RFC.`5246`.DigitallySigned(algorithm: .ecdsaSecp256r1Sha256, signature: [Byte(0xAA)])
            let message = IETF.RFC.`8422`.Handshake.ServerKeyExchange(params: params, signed: signed)
            #expect(message.bytes == params.bytes + [Byte(0x04), Byte(0x03), Byte(0x00), Byte(0x01), Byte(0xAA)])
            #expect(try IETF.RFC.`8422`.Handshake.ServerKeyExchange(binary: message.bytes) == message)
            #expect(try message.message.type == .init(rawValue: 12))

            let client = try IETF.RFC.`5246`.Random(Array(repeating: Byte(1), count: 32))
            let server = try IETF.RFC.`5246`.Random(Array(repeating: Byte(2), count: 32))
            #expect(message.signedContent(clientRandom: client, serverRandom: server) == client.bytes + server.bytes + params.bytes)
        }

        @Test
        func `A curve type other than named_curve is refused`() {
            let bytes = [Byte(1), Byte(0x00), Byte(0x1D), Byte(1), Byte(9)]
            #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.curveType(.init(rawValue: Byte(1)))) {
                try IETF.RFC.`8422`.ServerECDHParams(binary: bytes)
            }
        }

        @Test
        func `A cut signature is refused`() throws {
            let params = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: `IETF.RFC.8422 Tests`.point)
            #expect(throws: IETF.RFC.`8422`.Handshake.ServerKeyExchange.Error.signed(.truncated)) {
                try IETF.RFC.`8422`.Handshake.ServerKeyExchange(binary: params.bytes + [Byte(4), Byte(3), Byte(0), Byte(2)])
            }
        }
    }

    @Suite
    struct `ClientKeyExchange` {
        @Test
        func `The point is a 1-byte length and its bytes`() throws {
            let message = try IETF.RFC.`8422`.Handshake.ClientKeyExchange(point: `IETF.RFC.8422 Tests`.point)
            #expect(message.bytes == [Byte(32)] + `IETF.RFC.8422 Tests`.point)
            #expect(try IETF.RFC.`8422`.Handshake.ClientKeyExchange(binary: message.bytes) == message)
            #expect(try message.message.type == .init(rawValue: 16))
        }

        @Test
        func `An empty point is refused`() {
            #expect(throws: IETF.RFC.`8422`.Handshake.ClientKeyExchange.Error.pointLength(0)) {
                try IETF.RFC.`8422`.Handshake.ClientKeyExchange(point: [])
            }
        }
    }

    @Suite
    struct `Point formats` {
        @Test
        func `The extension is type 11 with uncompressed`() throws {
            let data = try IETF.RFC.`8422`.PointFormats.uncompressed.extensionData
            #expect(data.bytes == [Byte(0), Byte(11), Byte(0), Byte(2), Byte(1), Byte(0)])
            #expect(try IETF.RFC.`8422`.PointFormats(binary: data.data) == .uncompressed)
        }

        @Test
        func `An empty list is refused`() {
            #expect(throws: IETF.RFC.`8422`.PointFormats.Error.count(0)) {
                try IETF.RFC.`8422`.PointFormats(binary: [Byte(0)])
            }
        }
    }
}

extension `IETF.RFC.8422 Tests` {
    @Suite(.hang)
    struct `Cut and overlong wire data` {
        @Test
        func `A point format list that is cut or followed by more is refused with what is wrong`() {
            #expect(throws: IETF.RFC.`8422`.PointFormats.Error.truncated) {
                try IETF.RFC.`8422`.PointFormats(binary: [Byte(2), Byte(0)])
            }
            #expect(throws: IETF.RFC.`8422`.PointFormats.Error.trailingData(1)) {
                try IETF.RFC.`8422`.PointFormats(binary: [Byte(1), Byte(0), Byte(0)])
            }
        }

        @Test
        func `Curve parameters that stop after the curve type are refused as cut`() {
            #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.truncated) {
                try IETF.RFC.`8422`.ServerECDHParams(binary: [Byte(3)])
            }
        }

        @Test
        func `Curve parameters cut at any byte are refused as cut, and followed by more as overlong`() throws {
            let bytes = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: `IETF.RFC.8422 Tests`.point).bytes
            for length in 0..<bytes.count {
                #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.truncated) {
                    try IETF.RFC.`8422`.ServerECDHParams(binary: bytes.prefix(length))
                }
            }
            #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.trailingData(2)) {
                try IETF.RFC.`8422`.ServerECDHParams(binary: bytes + [Byte(0), Byte(0)])
            }
        }

        @Test
        func `A server key exchange with cut parameters is refused with what is wrong with them`() {
            #expect(throws: IETF.RFC.`8422`.Handshake.ServerKeyExchange.Error.params(.truncated)) {
                try IETF.RFC.`8422`.Handshake.ServerKeyExchange(binary: [Byte(3), Byte(0x00), Byte(0x1D), Byte(2), Byte(9)])
            }
        }

        @Test
        func `A client key exchange that is cut or followed by more is refused with what is wrong`() {
            #expect(throws: IETF.RFC.`8422`.Handshake.ClientKeyExchange.Error.truncated) {
                try IETF.RFC.`8422`.Handshake.ClientKeyExchange(binary: [Byte(2), Byte(9)])
            }
            #expect(throws: IETF.RFC.`8422`.Handshake.ClientKeyExchange.Error.trailingData(1)) {
                try IETF.RFC.`8422`.Handshake.ClientKeyExchange(binary: [Byte(1), Byte(9), Byte(9)])
            }
        }
    }
}

extension `IETF.RFC.8422 Tests` {
    @Suite
    struct `Curve parameters` {
        @Test
        func `A point holds 1 to 255 bytes`() throws {
            let longest = Array(repeating: Byte(7), count: 255)
            let params = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: longest)
            #expect(try IETF.RFC.`8422`.ServerECDHParams(binary: params.bytes) == params)
            #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.pointLength(0)) {
                try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: [])
            }
            #expect(throws: IETF.RFC.`8422`.ServerECDHParams.Error.pointLength(256)) {
                try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: longest + [Byte(7)])
            }
        }

        @Test
        func `The longest point is signed after both randoms`() throws {
            let random = try IETF.RFC.`5246`.Random(Array(repeating: Byte(1), count: 32))
            let params = try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .x25519, point: Array(repeating: Byte(7), count: 255))
            let content = IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(clientRandom: random, serverRandom: random, params: params)
            #expect(content == random.bytes + random.bytes + params.bytes)
            #expect(content.count == 2 * 32 + 4 + 255)
        }
    }
}
