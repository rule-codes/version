#if Coder
    public import Coder

    extension Version.Tools: Coder::Coder.Textual {

        public init(coded text: Swift::String) throws(Coder::Coder.Refusal) {
            guard let tools = Version.Tools(parsing: text) else {
                throw Coder::Coder.Refusal(expected: "tools version", text: text)
            }
            self = tools
        }

        public var coded: Swift::String { description }
    }
#endif
