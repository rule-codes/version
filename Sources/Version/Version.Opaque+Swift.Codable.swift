#if !hasFeature(Embedded)
    extension Version.Opaque: Swift::Codable {
        public init(from decoder: any Swift::Decoder) throws {
            self.init(try decoder.singleValueContainer().decode(Swift::String.self))
        }

        public func encode(to encoder: any Swift::Encoder) throws {
            var container = encoder.singleValueContainer()
            try container.encode(value)
        }
    }
#endif
