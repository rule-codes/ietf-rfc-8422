#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8422
    import Testing

    extension Allocations {
        static let point: [Byte] = [Byte(0x04), Byte(0x01), Byte(0x02)]
        static let clientRandom = try? IETF.RFC.`5246`.Random(Array(repeating: Byte(1), count: 32))
        static let serverRandom = try? IETF.RFC.`5246`.Random(Array(repeating: Byte(2), count: 32))
        static let params = try? IETF.RFC.`8422`.ServerECDHParams(namedCurve: .secp256r1, point: Self.point)
        static let signed = try? IETF.RFC.`5246`.DigitallySigned(
            algorithm: .ecdsaSecp256r1Sha256,
            signature: [Byte(0xAA)]
        )
        static let clientKeyExchange = try? IETF.RFC.`8422`.Handshake.ClientKeyExchange(point: Self.point)
        static let serverKeyExchange = Self.params.flatMap { params in
            Self.signed.map { IETF.RFC.`8422`.Handshake.ServerKeyExchange(params: params, signed: $0) }
        }

        @Test
        func `ServerECDHParams.init(namedCurve:point:) keeps the point it is given`() {
            Self.record("IETF.RFC.`8422`.ServerECDHParams.init(namedCurve:point:)", expected: 0) {
                Benchmark.consume(try? IETF.RFC.`8422`.ServerECDHParams(namedCurve: .secp256r1, point: Self.point))
            }
        }

        @Test
        func `ServerECDHParams.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage.
            Self.record("IETF.RFC.`8422`.ServerECDHParams.serialize(_:into:)", expected: 1) {
                guard let params = Self.params else { return }
                var buffer: [Byte] = []
                IETF.RFC.`8422`.ServerECDHParams.serialize(params, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ServerKeyExchange.init(params:signed:) keeps its parts`() {
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.init(params:signed:)", expected: 0) {
                guard let params = Self.params, let signed = Self.signed else { return }
                Benchmark.consume(IETF.RFC.`8422`.Handshake.ServerKeyExchange(params: params, signed: signed))
            }
        }

        @Test
        func `ServerKeyExchange.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage and grows once for the signature.
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.serialize(_:into:)", expected: 2) {
                guard let message = Self.serverKeyExchange else { return }
                var buffer: [Byte] = []
                IETF.RFC.`8422`.Handshake.ServerKeyExchange.serialize(message, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ServerKeyExchange.signedContent(clientRandom:serverRandom:params:) returns the bytes`() {
            // CEILING: it returns the content as an array.
            Self.record(
                "IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(clientRandom:serverRandom:params:)",
                expected: 1
            ) {
                guard let client = Self.clientRandom, let server = Self.serverRandom, let params = Self.params
                else { return }
                Benchmark.consume(
                    IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(
                        clientRandom: client,
                        serverRandom: server,
                        params: params
                    )
                )
            }
        }

        @Test
        func `ServerKeyExchange.signedContent(clientRandom:serverRandom:) returns the bytes`() {
            // CEILING: it returns the content as an array.
            Self.record(
                "IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(clientRandom:serverRandom:)",
                expected: 1
            ) {
                guard let client = Self.clientRandom, let server = Self.serverRandom,
                    let message = Self.serverKeyExchange
                else { return }
                Benchmark.consume(message.signedContent(clientRandom: client, serverRandom: server))
            }
        }

        @Test
        func `ServerKeyExchange.message frames the body`() {
            // CEILING: the message keeps the body's bytes, which grow once for the signature.
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.message", expected: 2) {
                guard let message = Self.serverKeyExchange else { return }
                Benchmark.consume(try? message.message)
            }
        }

        @Test
        func `ClientKeyExchange.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage.
            Self.record("IETF.RFC.`8422`.Handshake.ClientKeyExchange.serialize(_:into:)", expected: 1) {
                guard let message = Self.clientKeyExchange else { return }
                var buffer: [Byte] = []
                IETF.RFC.`8422`.Handshake.ClientKeyExchange.serialize(message, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ClientKeyExchange.message frames the body`() {
            // CEILING: the message keeps the body's bytes.
            Self.record("IETF.RFC.`8422`.Handshake.ClientKeyExchange.message", expected: 1) {
                guard let message = Self.clientKeyExchange else { return }
                Benchmark.consume(try? message.message)
            }
        }

        @Test
        func `PointFormats.extensionData frames the list`() {
            // CEILING: the extension keeps the list's bytes.
            Self.record("IETF.RFC.`8422`.PointFormats.extensionData", expected: 1) {
                Benchmark.consume(try? IETF.RFC.`8422`.PointFormats.uncompressed.extensionData)
            }
        }
    }
#endif
