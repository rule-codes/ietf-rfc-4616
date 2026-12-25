public import Byte

extension IETF.RFC.`4616` {

    @frozen public struct Message: Hashable {

        public let authorization: Part?

        public let authentication: Part

        public let password: Password

        public init(authorization: Part? = nil, authentication: Part, password: Password) {
            self.authorization = authorization
            self.authentication = authentication
            self.password = password
        }
    }
}

extension IETF.RFC.`4616`.Message {

    @inlinable
    public init(utf8 bytes: some Swift::Collection<Byte>) throws(Error) {
        let isSeparator = { (byte: Byte) in byte.bitPattern == 0 }
        guard let first = bytes.firstIndex(where: isSeparator),
            let second = bytes[bytes.index(after: first)...].firstIndex(where: isSeparator),
            !bytes[bytes.index(after: second)...].contains(where: isSeparator)
        else { throw .separators(bytes.count(where: isSeparator)) }

        let name = bytes[..<first]
        let authorization: IETF.RFC.`4616`.Part? =
            name.isEmpty ? nil : try Self.part(name, as: .authorization)
        let authentication = try Self.part(bytes[bytes.index(after: first)..<second], as: .authentication)
        let password = IETF.RFC.`4616`.Password(
            try Self.part(bytes[bytes.index(after: second)...], as: .password)
        )

        self.init(authorization: authorization, authentication: authentication, password: password)
    }

    @usableFromInline
    static func part(
        _ bytes: some Swift::Collection<Byte>,
        as field: Field
    ) throws(Error) -> IETF.RFC.`4616`.Part {
        guard let value = String(validating: bytes.lazy.map(\.bitPattern), as: UTF8.self) else { throw .encoding(field) }
        do throws(IETF.RFC.`4616`.Part.Error) {
            return try IETF.RFC.`4616`.Part(value)
        } catch {
            throw .invalid(field, error)
        }
    }
}

extension [Byte] {

    public init(_ message: IETF.RFC.`4616`.Message) {
        let authorization = message.authorization?.value ?? ""
        let text = "\(authorization)\0\(message.authentication.value)\0\(message.password.value)"
        self = text.utf8.map(Byte.init(bitPattern:))
    }
}
