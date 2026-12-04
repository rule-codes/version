#if Carrier
    import Carrier
    import Testing
    import Version
    import Version_Carrier

    extension Version.Semantic {
        @Suite struct `Carrier conformance` {
            @Test
            func `A semantic version carries itself`() {
                let version = Version.Semantic(major: 1, minor: 2, patch: 3)
                #expect(version.underlying == version)
                #expect(Version.Semantic(version) == version)
            }
        }
    }
#endif
