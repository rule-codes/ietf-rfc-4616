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

    public init(utf8 bytes: some Swift::Collection<Byte>) throws(Error) {
        let fields = bytes.map(\.bitPattern).split(separator: 0, omittingEmptySubsequences: false)
        guard fields.count == 3 else { throw .separators(fields.dropFirst().count) }

        let authorization: IETF.RFC.`4616`.Part? =
            fields[0].isEmpty ? nil : try Self.part(fields[0], as: .authorization)
        let authentication = try Self.part(fields[1], as: .authentication)
        let secret = try Self.part(fields[2], as: .password)

        let password: IETF.RFC.`4616`.Password
        do throws(IETF.RFC.`4616`.Part.Error) {
            password = try IETF.RFC.`4616`.Password(secret.value)
        } catch {
            throw .invalid(.password, error)
        }

        self.init(authorization: authorization, authentication: authentication, password: password)
    }

    private static func part(
        _ bytes: ArraySlice<UInt8>,
        as field: Field
    ) throws(Error) -> IETF.RFC.`4616`.Part {
        guard let value = String(validating: bytes, as: UTF8.self) else { throw .encoding(field) }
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
