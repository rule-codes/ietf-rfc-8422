#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_8422
    import Testing

    extension Allocations {
        static let point: [Byte] = [Byte(0x04), Byte(0x01), Byte(0x02)]
        static let clientRandom: IETF.RFC.`5246`.Random = {
            do throws(IETF.RFC.`5246`.Random.Error) {
                return try IETF.RFC.`5246`.Random(Array(repeating: Byte(1), count: 32))
            } catch {
                preconditionFailure("32 bytes make a random: \(error)")
            }
        }()
        static let serverRandom: IETF.RFC.`5246`.Random = {
            do throws(IETF.RFC.`5246`.Random.Error) {
                return try IETF.RFC.`5246`.Random(Array(repeating: Byte(2), count: 32))
            } catch {
                preconditionFailure("32 bytes make a random: \(error)")
            }
        }()
        static let params: IETF.RFC.`8422`.ServerECDHParams = {
            do throws(IETF.RFC.`8422`.ServerECDHParams.Error) {
                return try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .secp256r1, point: Self.point)
            } catch {
                preconditionFailure("a point of 3 bytes makes parameters: \(error)")
            }
        }()
        static let signed: IETF.RFC.`5246`.DigitallySigned = {
            do throws(IETF.RFC.`5246`.DigitallySigned.Error) {
                return try IETF.RFC.`5246`.DigitallySigned(
                    algorithm: .ecdsaSecp256r1Sha256,
                    signature: [Byte(0xAA)]
                )
            } catch {
                preconditionFailure("a signature of 1 byte is kept: \(error)")
            }
        }()
        static let clientKeyExchange: IETF.RFC.`8422`.Handshake.ClientKeyExchange = {
            do throws(IETF.RFC.`8422`.Handshake.ClientKeyExchange.Error) {
                return try IETF.RFC.`8422`.Handshake.ClientKeyExchange(point: Self.point)
            } catch {
                preconditionFailure("a point of 3 bytes makes a key exchange: \(error)")
            }
        }()
        static let serverKeyExchange = IETF.RFC.`8422`.Handshake.ServerKeyExchange(params: Self.params, signed: Self.signed)

        @Test
        func `ServerECDHParams.init(namedCurve:point:) keeps the point it is given`() {
            Self.record("IETF.RFC.`8422`.ServerECDHParams.init(namedCurve:point:)", expected: 0) {
                do throws(IETF.RFC.`8422`.ServerECDHParams.Error) {
                    Benchmark.consume(try IETF.RFC.`8422`.ServerECDHParams(namedCurve: .secp256r1, point: Self.point))
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `ServerECDHParams.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage.
            Self.record("IETF.RFC.`8422`.ServerECDHParams.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`8422`.ServerECDHParams.serialize(Self.params, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ServerKeyExchange.init(params:signed:) keeps its parts`() {
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.init(params:signed:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`8422`.Handshake.ServerKeyExchange(params: Self.params, signed: Self.signed))
            }
        }

        @Test
        func `ServerKeyExchange.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage and grows once for the signature.
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.serialize(_:into:)", expected: 2) {
                var buffer: [Byte] = []
                IETF.RFC.`8422`.Handshake.ServerKeyExchange.serialize(Self.serverKeyExchange, into: &buffer)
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
                Benchmark.consume(
                    IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(
                        clientRandom: Self.clientRandom,
                        serverRandom: Self.serverRandom,
                        params: Self.params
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
                Benchmark.consume(Self.serverKeyExchange.signedContent(clientRandom: Self.clientRandom, serverRandom: Self.serverRandom))
            }
        }

        @Test
        func `ServerKeyExchange.message frames the body`() {
            // CEILING: the message keeps the body's bytes, which grow once for the signature.
            Self.record("IETF.RFC.`8422`.Handshake.ServerKeyExchange.message", expected: 2) {
                do throws(IETF.RFC.`9846`.Handshake.Message.Error) {
                    Benchmark.consume(try Self.serverKeyExchange.message)
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `ClientKeyExchange.serialize(_:into:) writes into the buffer`() {
            // CEILING: the empty buffer makes its storage.
            Self.record("IETF.RFC.`8422`.Handshake.ClientKeyExchange.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                IETF.RFC.`8422`.Handshake.ClientKeyExchange.serialize(Self.clientKeyExchange, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `ClientKeyExchange.message frames the body`() {
            // CEILING: the message keeps the body's bytes.
            Self.record("IETF.RFC.`8422`.Handshake.ClientKeyExchange.message", expected: 1) {
                do throws(IETF.RFC.`9846`.Handshake.Message.Error) {
                    Benchmark.consume(try Self.clientKeyExchange.message)
                } catch {
                    Issue.record(error)
                }
            }
        }

        @Test
        func `PointFormats.extensionData frames the list`() {
            // CEILING: the extension keeps the list's bytes.
            Self.record("IETF.RFC.`8422`.PointFormats.extensionData", expected: 1) {
                do throws(IETF.RFC.`9846`.Extension.Data.Error) {
                    Benchmark.consume(try IETF.RFC.`8422`.PointFormats.uncompressed.extensionData)
                } catch {
                    Issue.record(error)
                }
            }
        }
    }
#endif
