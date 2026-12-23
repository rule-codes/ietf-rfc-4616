import Byte
import IETF_RFC_4616
import Testing

@Suite
struct `IETF.RFC.4616.Message Tests` {

    static func bytes(_ text: String) -> [Byte] {
        text.utf8.map(Byte.init(bitPattern:))
    }

    @Test
    func `the first example of section 4 is written and read`() throws {
        let message = try IETF.RFC.`4616`.Message(authentication: .init("tim"), password: .init("tanstaaftanstaaf"))
        let wire = Self.bytes("\0tim\0tanstaaftanstaaf")

        #expect([Byte](message) == wire)
        #expect(wire.count == 21)
        #expect(try IETF.RFC.`4616`.Message(utf8: wire) == message)
    }

    @Test
    func `the second example of section 4 names an authorization identity`() throws {
        let message = try IETF.RFC.`4616`.Message(
            authorization: .init("Ursel"),
            authentication: .init("Kurt"),
            password: .init("xipj3plmq")
        )
        let wire = Self.bytes("Ursel\0Kurt\0xipj3plmq")

        #expect([Byte](message) == wire)
        #expect(wire.count == 20)
        #expect(try IETF.RFC.`4616`.Message(utf8: wire) == message)
    }

    @Test
    func `characters outside ASCII travel in each part as UTF-8`() throws {
        let message = try IETF.RFC.`4616`.Message(
            authorization: .init("Zoë"),
            authentication: .init("Jürgen"),
            password: .init("pässwörd🔑")
        )

        #expect(try IETF.RFC.`4616`.Message(utf8: [Byte](message)) == message)
        #expect([Byte](message) == Self.bytes("Zoë\0Jürgen\0pässwörd🔑"))
    }

    @Test
    func `a part of 255 octets and more is accepted`() throws {
        let long = String(repeating: "a", count: 1000)
        let message = try IETF.RFC.`4616`.Message(utf8: Self.bytes("\(long)\0\(long)\0\(long)"))

        #expect(message.password.value == long)
    }

    @Test
    func `no part holds a NUL`() {
        #expect(throws: IETF.RFC.`4616`.Part.Error.null) { try IETF.RFC.`4616`.Part("a\0b") }
        #expect(throws: IETF.RFC.`4616`.Part.Error.null) { try IETF.RFC.`4616`.Password("a\0b") }
        #expect(throws: IETF.RFC.`4616`.Message.Error.separators(3)) {
            try IETF.RFC.`4616`.Message(utf8: Self.bytes("\0tim\0pass\0word"))
        }
    }

    @Test(arguments: [("tim", 0), ("tim\0secret", 1), ("", 0)])
    func `a message has two separators`(text: String, count: Int) {
        #expect(throws: IETF.RFC.`4616`.Message.Error.separators(count)) {
            try IETF.RFC.`4616`.Message(utf8: Self.bytes(text))
        }
    }

    @Test
    func `the authentication identity and the password are not empty`() {
        #expect(throws: IETF.RFC.`4616`.Message.Error.invalid(.authentication, .empty)) {
            try IETF.RFC.`4616`.Message(utf8: Self.bytes("\0\0secret"))
        }
        #expect(throws: IETF.RFC.`4616`.Message.Error.invalid(.password, .empty)) {
            try IETF.RFC.`4616`.Message(utf8: Self.bytes("\0tim\0"))
        }
    }

    @Test(arguments: [IETF.RFC.`4616`.Message.Field.authorization, .authentication, .password])
    func `a part that is not UTF-8 is refused`(field: IETF.RFC.`4616`.Message.Field) {
        var parts = [Self.bytes("a"), Self.bytes("b"), Self.bytes("c")]
        let index = field == .authorization ? 0 : field == .authentication ? 1 : 2
        parts[index] = [Byte(bitPattern: 0xC0), Byte(bitPattern: 0xAF)]
        let wire = Array(parts.joined(separator: [Byte(bitPattern: 0)]))

        #expect(throws: IETF.RFC.`4616`.Message.Error.encoding(field)) {
            try IETF.RFC.`4616`.Message(utf8: wire)
        }
    }

    @Test
    func `a printed value shows no password`() throws {
        let message = try IETF.RFC.`4616`.Message(authentication: .init("tim"), password: .init("tanstaaftanstaaf"))
        var dumped = ""
        dump(message, to: &dumped)
        dump(message.password, to: &dumped)

        for text in [dumped, "\(message)", String(reflecting: message), "\(message.password)"] {
            #expect(!text.contains("tanstaaf"))
        }
        #expect("\(message.password)" == "<redacted>")
    }
}
