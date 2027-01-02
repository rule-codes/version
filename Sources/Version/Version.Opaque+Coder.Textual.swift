#if Coder
    public import Coder

    extension Version.Opaque: Coder::Coder.Textual {

        public init(coded text: Swift::String) {
            self.init(text)
        }

        public var coded: Swift::String { value }
    }
#endif
