extension IETF.RFC.`4616`.Message {

    @frozen public enum Error: Swift::Error, Hashable {

        case separators(_ count: Int)

        case encoding(_ field: Field)

        case invalid(_ field: Field, _ error: IETF.RFC.`4616`.Part.Error)
    }
}
