#if Serializer
    import Byte
    import Version
    import Serializer
    import Testing

    enum `Version.Serializer Tests` {}

    extension `Version.Serializer Tests` {
        @Suite struct `Version Serializer Tests` {
            @Test
            func `Semantic serializer emits canonical bytes`() {
                let version = Version.Semantic(
                    major: 1,
                    minor: 2,
                    patch: 3,
                    prerelease: [.alphanumeric("rc"), .numeric(1)],
                    build: ["build", "42"]
                )
                var bytes: [Byte] = []
                Version.Semantic.Serializer().serialize(version, into: &bytes)
                #expect(Swift::String(decoding: bytes.map(\.bitPattern), as: Swift::UTF8.self) == "1.2.3-rc.1+build.42")
            }

            @Test
            func `Tools serializer preserves omitted patch`() {
                let version = Version.Tools(major: 6, minor: 4)
                var bytes: [Byte] = []
                Version.Tools.Serializer().serialize(version, into: &bytes)
                #expect(Swift::String(decoding: bytes.map(\.bitPattern), as: Swift::UTF8.self) == "6.4")
            }
        }
    }

    extension `Version.Serializer Tests`.`Version Serializer Tests` {
        @Test func `tools serializer distinguishes omitted and explicit zero patch`() {
            var bytes: [Byte] = []
            Version.Tools.Serializer().serialize(.init(major: 6, minor: 4, patch: 0), into: &bytes)
            #expect(bytes.map(\.bitPattern) == Array("6.4.0".utf8))
        }
    }
#endif
