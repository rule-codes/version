#if Coder
    import Coder
    import Testing
    import Version

    @Suite struct `Version.Tools+Coder.Textual Tests` {

        @Test func `a tools version is coded as its text`() throws {
            #expect(try Version.Tools(coded: "6.4").coded == "6.4")
            #expect(try Version.Tools(coded: "6.4.1").coded == "6.4.1")
        }

        @Test func `another text is refused`() {
            #expect(throws: Coder::Coder.Refusal(expected: "tools version", found: #""six""#)) {
                try Version.Tools(coded: "six")
            }
        }
    }
#endif
