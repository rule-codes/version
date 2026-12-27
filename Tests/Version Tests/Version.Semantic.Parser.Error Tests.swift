#if Parser && Serializer
    import Byte
    import Ordinal
    import Testing
    import Text
    import Version

    extension Version.Semantic.Parser.Error {
        @Suite struct Test {

            @Test
            func `Leading zero in MAJOR reports the digit-run range`() {
                var input = [Byte](utf8: "01.0.0")[...]
                do {
                    _ = try Version.Semantic.Parser().parse(&input)
                    Issue.record("expected throw")
                } catch let error {
                    #expect(error.range.start.underlying.rawValue == 0)
                    #expect(error.range.end.underlying.rawValue == 2)
                }
            }

            @Test
            func `Two-component core reports range at end of input`() {
                var input = [Byte](utf8: "1.2")[...]
                do {
                    _ = try Version.Semantic.Parser().parse(&input)
                    Issue.record("expected throw")
                } catch let error {
                    #expect(error.range.start.underlying.rawValue == 3)
                    #expect(error.range.end.underlying.rawValue == 3)
                }
            }

            @Test
            func `A numeric prerelease beyond the greatest unsigned integer is read`() throws {
                let digits = "\(UInt.max)0"
                var input = [Byte](utf8: "1.0.0-" + digits)[...]
                let value = try Version.Semantic.Parser().parse(&input)
                #expect(value.prerelease.map { "\($0)" } == ["numeric(\(digits))"])
                #expect(input.isEmpty)
            }

            @Test
            func `A non-SemVer byte ends the prerelease and is left unconsumed`() throws {
                var input = [Byte](utf8: "1.0.0-alpha!")[...]
                let value = try Version.Semantic.Parser().parse(&input)
                #expect(value.prerelease == [.alphanumeric("alpha")])
                #expect(input.map(\.bitPattern) == Array("!".utf8))
            }

            @Test
            func `Empty prerelease reports the dash-following position`() {
                var input = [Byte](utf8: "1.0.0-")[...]
                do {
                    _ = try Version.Semantic.Parser().parse(&input)
                    Issue.record("expected throw")
                } catch let error {
                    #expect(error.range.start.underlying.rawValue == 6)
                    #expect(error.range.end.underlying.rawValue == 6)
                }
            }

            @Test(
                arguments: [
                    ("", .invalidVersionCoreIdentifier(input: "", identifier: "", range: Self.range(0, 0)), ""),
                    ("1.02.3", .invalidVersionCoreIdentifier(input: "1.02.3", identifier: "02", range: Self.range(2, 4)), "02.3"),
                    ("1.2-a.b", .invalidVersionCoreIdentifierCount(input: "1.2-a.b", found: 2, range: Self.range(3, 3)), "-a.b"),
                    ("1+a.b", .invalidVersionCoreIdentifierCount(input: "1+a.b", found: 1, range: Self.range(1, 1)), "+a.b"),
                    ("1.0.0-a..b", .emptyPreReleaseIdentifier(input: "1.0.0-a..b", range: Self.range(8, 8)), ".b"),
                    ("1.0.0-a.01 x", .leadingZeroInNumericPreReleaseIdentifier(input: "1.0.0-a.01", identifier: "01", range: Self.range(8, 10)), "01 x"),
                    ("1.0.0+a.", .emptyBuildMetadataIdentifier(input: "1.0.0+a.", range: Self.range(8, 8)), ""),
                    (
                        "1.\(UInt.max)0.3",
                        .overflowingVersionCoreIdentifier(
                            input: "1.\(UInt.max)0.3",
                            identifier: "\(UInt.max)0",
                            range: Self.range(2, 3 + UInt("\(UInt.max)".utf8.count))
                        ), "\(UInt.max)0.3"
                    ),
                ] as [(String, Version.Semantic.Parser.Error, String)]
            )
            func `Each refusal states its reason, text and range, and leaves the input at the refused part`(
                _ text: String,
                _ refusal: Version.Semantic.Parser.Error,
                _ rest: String
            ) {
                var input = [Byte](utf8: "x" + text).dropFirst()
                do throws(Version.Semantic.Parser.Error) {
                    _ = try Version.Semantic.Parser().parse(&input)
                    Issue.record("expected throw")
                } catch {
                    #expect(error == refusal)
                    #expect(input.map(\.bitPattern) == Array(rest.utf8))
                }
            }

            @Test
            func `Every refusal gives the text it read and the range it refused`() {
                let range = Self.range(1, 2)
                let refusals: [Version.Semantic.Parser.Error] = [
                    .invalidVersionCoreIdentifierCount(input: "read", found: 1, range: range),
                    .invalidVersionCoreIdentifier(input: "read", identifier: "", range: range),
                    .overflowingVersionCoreIdentifier(input: "read", identifier: "", range: range),
                    .emptyPreReleaseIdentifier(input: "read", range: range),
                    .leadingZeroInNumericPreReleaseIdentifier(input: "read", identifier: "", range: range),
                    .emptyBuildMetadataIdentifier(input: "read", range: range),
                ]
                for refusal in refusals {
                    #expect(refusal.input == "read")
                    #expect(refusal.range == range)
                }
            }

            static func range(_ start: UInt, _ end: UInt) -> Text.Range {
                do throws(Text.Range.Error) { return try Text.Range(start: .init(Ordinal(start)), end: .init(Ordinal(end))) } catch { fatalError("\(error)") }
            }

            @Test(arguments: [
                ("1.2", "1.2"), ("01.0.0", "01.0.0"), ("1.0.0- x", "1.0.0-"), ("1.0.0-01", "1.0.0-01"), ("1.0.0+", "1.0.0+"),
            ])
            func `A refused version reports the text it read, up to the first byte no version has`(_ text: String, _ read: String) {
                var input = Swift::ArraySlice([Byte](utf8: text))
                do {
                    _ = try Version.Semantic.Parser().parse(&input)
                    Issue.record("expected throw")
                } catch let error {
                    #expect(error.input == read)
                }
            }
        }
    }
#endif
