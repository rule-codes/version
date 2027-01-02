#if Coder
    import Coder
    import Testing
    import Version

    @Suite struct `Version.Semantic+Coder.Textual Tests` {

        @Test(arguments: ["1.2.3", "1.0.0-beta.1", "1.0.0-rc.1+build.5"])
        func `a semantic version is coded as its text`(_ text: Swift::String) throws {
            #expect(try Version.Semantic(coded: text).coded == text)
        }

        @Test func `another text is refused`() {
            #expect(throws: Coder::Coder.Refusal(expected: "semantic version", found: #""1.2""#)) {
                try Version.Semantic(coded: "1.2")
            }
        }
    }
#endif
