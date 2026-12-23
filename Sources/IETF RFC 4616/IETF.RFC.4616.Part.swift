extension IETF.RFC.`4616` {

    @frozen public struct Part: Hashable {

        public let value: String

        public init(_ value: String) throws(Error) {
            guard !value.isEmpty else { throw .empty }
            guard !value.utf8.contains(0) else { throw .null }
            self.value = value
        }
    }
}

extension IETF.RFC.`4616`.Part {

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.value.utf8.elementsEqual(rhs.value.utf8)
    }

    public func hash(into hasher: inout Hasher) {
        for byte in value.utf8 { hasher.combine(byte) }
    }
}
