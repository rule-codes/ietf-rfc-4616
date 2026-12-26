import IETF_RFC_4616
import Testing

@Suite
struct `IETF.RFC.4616.Part Tests` {

    @Test
    func `parts are equal and hash together only when their octets are`() throws {
        let composed = try IETF.RFC.`4616`.Part("Zo\u{EB}")
        let decomposed = try IETF.RFC.`4616`.Part("Zoe\u{308}")

        #expect(composed != decomposed)
        #expect(Set([composed, decomposed, composed]) == [composed, decomposed])
        #expect(Set([composed, decomposed, composed]).count == 2)
    }
}
