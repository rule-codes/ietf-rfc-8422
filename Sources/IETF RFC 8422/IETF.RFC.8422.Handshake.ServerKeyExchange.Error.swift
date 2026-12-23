public import IETF_RFC_5246

extension IETF.RFC.`8422`.Handshake.ServerKeyExchange {
    @frozen public enum Error: Swift.Error, Equatable {
        case params(IETF.RFC.`8422`.ServerECDHParams.Error)

        case signed(IETF.RFC.`5246`.DigitallySigned.Error)
    }
}

extension IETF.RFC.`8422`.Handshake.ServerKeyExchange.Error: Swift.Hashable {}
