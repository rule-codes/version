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

extension Version.Opaque: Swift::Codable {
    public init(from decoder: any Swift::Decoder) throws {
        self.init(try decoder.singleValueContainer().decode(Swift::String.self))
    }

    public func encode(to encoder: any Swift::Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encode(value)
    }
}
