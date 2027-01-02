#if Coder
    public import Coder

    extension Version.Semantic: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            guard let version = Version.Semantic(parsing: text) else {
                throw Coder::Coder.Refusal(expected: "semantic version", text: text)
            }
            self = version
        }

        public var coded: Swift::String { description }
    }
#endif
