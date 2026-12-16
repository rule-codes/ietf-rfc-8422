# ietf-rfc-8422

Use this package when a TLS 1.2 handshake agrees an ECDHE key. Start from `IETF.RFC.`8422`.Handshake.ServerKeyExchange`, with `IETF.RFC.`8422`.ServerECDHParams` for the server's key, `IETF.RFC.`8422`.Handshake.ClientKeyExchange` for the client's, and `IETF.RFC.`8422`.PointFormats` for the ec_point_formats extension. It holds the wire forms only: it doesn't compute the shared secret or check the signature. For the signed struct and the randoms, use ietf-rfc-5246; for named groups and the extension envelope, ietf-rfc-8446.

## Laws

- ServerECDHParams is the curve type named_curve (3), the 2-byte named group of RFC 8446, then the point as a 1-byte length and 1 to 255 bytes. A curve type other than named_curve is refused.
- The ServerKeyExchange is its params followed by a digitally-signed struct. The content its signature covers is the client random, the server random, then the params, as `IETF.RFC.`8422`.Handshake.ServerKeyExchange.signedContent(clientRandom:serverRandom:)` gives it.
- The ClientKeyExchange is the client's point as a 1-byte length and 1 to 255 bytes.
- The handshake types are 12 for ServerKeyExchange and 16 for ClientKeyExchange.
- The ec_point_formats extension is type 11, a list of 1 to 255 formats; `IETF.RFC.`8422`.PointFormats.uncompressed` holds only uncompressed (0).
- Parsing must use up every byte. Too few bytes fail as truncated, bytes left over fail as trailing data.
