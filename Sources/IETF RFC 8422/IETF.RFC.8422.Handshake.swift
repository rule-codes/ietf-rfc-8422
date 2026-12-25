internal import Binary
public import IETF_RFC_9846

extension IETF.RFC.`8422` {
    @frozen public enum Handshake {}
}

extension IETF.RFC.`8422`.Handshake {
    static func message<Body: Binary.Serializable>(
        _ type: IETF.RFC.`9846`.Handshake.MessageType,
        _ body: Body
    ) throws(IETF.RFC.`9846`.Handshake.Message.Error) -> IETF.RFC.`9846`.Handshake.Message {
        try IETF.RFC.`9846`.Handshake.Message(type: type, body: body.bytes)
    }
}
