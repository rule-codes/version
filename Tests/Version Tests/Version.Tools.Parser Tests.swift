#if Parser && Serializer
    import Version
    import Byte
    import Ordinal
    import Serializer
    import Tagged
    import Testing
    import Text

    enum `Version.Tools.Parser Tests` {}

    extension `Version.Tools.Parser Tests` {
        @Suite struct `Version.Tools Parser Tests` {

            @Test
            func `Parses two- and three-component tools versions`() throws(Version.Tools.Parser.Error) {
                var twoComponent = [Byte](utf8: "6.4")[...]
                let first = try Version.Tools.Parser().parse(&twoComponent)
                #expect(first.major.underlying == 6)
                #expect(first.minor.underlying == 4)
                #expect(first.patch == nil)

                var threeComponent = [Byte](utf8: "6.4.1")[...]
                let second = try Version.Tools.Parser().parse(&threeComponent)
                #expect(second.patch?.underlying == 1)
            }

            @Test
            func `Serializer round-trips tools versions`() throws(Version.Tools.Parser.Error) {
                var input = [Byte](utf8: "6.4.1")[...]
                let version = try Version.Tools.Parser().parse(&input)
                var output: [Byte] = []
                Version.Tools.Serializer().serialize(version, into: &output)
                #expect(Swift::String(decoding: output.map(\.bitPattern), as: Swift::UTF8.self) == "6.4.1")
            }

            @Test
            func `Default parser uses byte input`() throws(Version.Tools.Parser.Error) {
                var input = [Byte](utf8: "6.4")[...]
                let version = try Version.Tools.parser.parse(&input)
                #expect(version.major.underlying == 6)
                #expect(version.minor.underlying == 4)
            }

            @Test(
                arguments: [
                    ("6", "6", 1, 1),
                    ("6.", "6.", 2, 2),
                    ("6.04", "6.04", 2, 4),
                    ("6.4.x", "6.4.", 4, 4),
                    ("\(UInt.max)0.4", "\(UInt.max)0.4", 0, UInt("\(UInt.max)0".utf8.count)),
                ] as [(String, String, UInt, UInt)]
            )
            func `A refused tools version reports the text it read and where it went wrong`(_ text: String, _ read: String, _ start: UInt, _ end: UInt) {
                var input = Swift::ArraySlice([Byte](utf8: text))
                do {
                    _ = try Version.Tools.parser.parse(&input)
                    Issue.record("expected throw")
                } catch let error {
                    #expect(error.input == read)
                    #expect(error.range.start.underlying.rawValue == start)
                    #expect(error.range.end.underlying.rawValue == end)
                }
            }

            @Test(arguments: [("0.0.0", 0, 0, 0), ("10.0.\(UInt.max)", 10, 0, UInt.max)] as [(String, UInt, UInt, UInt)])
            func `A zero alone and the greatest component are read`(_ text: String, _ major: UInt, _ minor: UInt, _ patch: UInt) {
                #expect(Version.Tools(parsing: text) == Version.Tools(major: .init(major), minor: .init(minor), patch: .init(patch)))
                #expect(
                    Version.Semantic(parsing: text)
                        == Version.Semantic(major: .init(major), minor: .init(minor), patch: .init(patch))
                )
            }

            @Test
            func `Parsing a string takes the whole string or nothing`() {
                #expect(Version.Tools(parsing: "6.4.1") == Version.Tools(major: 6, minor: 4, patch: 1))
                #expect(Version.Tools(parsing: "6.4 ") == nil)
                #expect(Version.Tools(parsing: "6") == nil)
            }
        }
    }
#endif
