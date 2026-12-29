# ietf-rfc-8422

An independent implementation of IETF RFC 8422. Not affiliated with, endorsed by or certified by the IETF.

Use this package when you build or read the elliptic-curve wire forms of TLS 1.2 key exchange, as RFC 8422 defines them.

Class: standard.

Licence: AGPL 3.0 only, or the [commercial licence](https://rule.codes/licence), from €2,000 a year.

## Install

- `.package(url: "https://github.com/rule-codes/ietf-rfc-8422", branch: "main")`
- `.product(name: "IETF RFC 8422", package: "ietf-rfc-8422")`

Module `Either` here has the same name as the one of pointfreeco/swift-prelude; to use both, write:

`.product(name: "Either", package: "swift-prelude", moduleAliases: ["Either": "PointFreeEither"])`

Module `Tagged` here has the same name as the one of pointfreeco/swift-tagged; to use both, write:

`.product(name: "Tagged", package: "swift-tagged", moduleAliases: ["Tagged": "PointFreeTagged"])`

## Products

- `IETF RFC 8422` (library)

## Platforms

- macOS 27
- iOS 27
- tvOS 27
- watchOS 27
- visionOS 27

## Interface

### IETF_RFC_8422

- `IETF.RFC.8422` (enum)
- `IETF.RFC.8422.ECCurveType` (struct)
- `IETF.RFC.8422.ECPointFormat` (struct)
- `IETF.RFC.8422.Handshake` (enum)
- `IETF.RFC.8422.Handshake.ClientKeyExchange` (struct)
- `IETF.RFC.8422.Handshake.ClientKeyExchange.Error` (enum)
- `IETF.RFC.8422.Handshake.ServerKeyExchange` (struct)
- `IETF.RFC.8422.Handshake.ServerKeyExchange.Error` (enum)
- `IETF.RFC.8422.PointFormats` (struct)
- `IETF.RFC.8422.PointFormats.Error` (enum)
- `IETF.RFC.8422.ServerECDHParams` (struct)
- `IETF.RFC.8422.ServerECDHParams.Error` (enum)

## Later documents

- Does not follow RFC 9846: It does not repeat the ServerKeyExchange and ClientKeyExchange messages or the point formats extension of TLS 1.2, which a client still needs for a server that speaks only TLS 1.2.

## Left out

RFC 9846 replaced RFC 8422 in July 2026. This package stays with RFC 8422 on purpose. RFC 9846 describes the key exchange of TLS 1.3; it does not repeat the ServerKeyExchange and ClientKeyExchange messages or the point formats extension of TLS 1.2, and a client still needs those for a server that speaks only TLS 1.2.
