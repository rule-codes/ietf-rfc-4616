extension IETF.RFC.`4616`.Message {

    @frozen public enum Field: Hashable {

        case authorization

        case authentication

        case password
    }
}
