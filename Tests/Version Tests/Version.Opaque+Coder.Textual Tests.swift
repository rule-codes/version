#if Coder
    import Coder
    import Testing
    import Version

    @Suite struct `Version.Opaque+Coder.Textual Tests` {

        @Test func `an opaque version is coded as its text`() {
            #expect(Version.Opaque(coded: "2026-01-alpha").coded == "2026-01-alpha")
        }
    }
#endif
