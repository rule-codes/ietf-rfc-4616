extension IETF.RFC.`4616` {

    @frozen public struct Password: Hashable {

        private let part: Part

        public init(_ part: Part) {
            self.part = part
        }

        public init(_ value: String) throws(Part.Error) {
            try self.init(Part(value))
        }
    }
}

extension IETF.RFC.`4616`.Password {

    public var value: String {
        part.value
    }
}

extension IETF.RFC.`4616`.Password: CustomStringConvertible, CustomDebugStringConvertible, CustomReflectable {

    public var description: String {
        "<redacted>"
    }

    public var debugDescription: String {
        description
    }

    public var customMirror: Mirror {
        Mirror(self, children: [:])
    }
}
