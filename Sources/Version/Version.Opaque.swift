extension Version {

    @frozen public struct Opaque: Swift::Sendable, Swift::Hashable {

        public let value: Swift::String

        public init(_ value: Swift::String) {
            self.value = value
        }
    }
}

extension Version.Opaque: Swift::CustomStringConvertible {
    public var description: Swift::String { value }
}
