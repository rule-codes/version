#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Version
    import Version_Calendar

    extension Allocations {
        static let invalid = "a"
        static let release = "1.2.3"
        static let prerelease = "1.2.3-alpha.1"

        @Test
        func `Calendar init parsing an invalid text by hand`() {
            Self.record("Version.Calendar.init(parsing:)", expected: 6) {
                do {
                    Benchmark.consume(try Version.Calendar(parsing: Self.invalid))
                } catch {}
            }
        }

        @Test
        func `Semantic init parsing an invalid text by hand`() {
            Self.record("Version.Semantic.init(parsing:)", expected: 3) {
                Benchmark.consume(Version.Semantic(parsing: Self.invalid))
            }
        }

        @Test
        func `Semantic init parsing a release version by hand`() {
            Self.record("Version.Semantic.init(parsing:)", expected: 5) {
                Benchmark.consume(Version.Semantic(parsing: Self.release))
            }
        }

        @Test
        func `Semantic init parsing a prerelease version by hand`() {
            Self.record("Version.Semantic.init(parsing:)", expected: 4) {
                Benchmark.consume(Version.Semantic(parsing: Self.prerelease))
            }
        }

        @Test
        func `Tools init parsing an invalid text by hand`() {
            Self.record("Version.Tools.init(parsing:)", expected: 2) {
                Benchmark.consume(Version.Tools(parsing: Self.invalid))
            }
        }

        @Test
        func `Semantic bumps by hand`() {
            let version = Version.Semantic(major: 1, minor: 2, patch: 3)
            Self.record("Version.Semantic.Bumped.major", expected: 0) { Benchmark.consume(version.bumped.major) }
            Self.record("Version.Semantic.Bumped.minor", expected: 0) { Benchmark.consume(version.bumped.minor) }
            Self.record("Version.Semantic.Bumped.patch", expected: 0) { Benchmark.consume(version.bumped.patch) }
        }
    }
#endif
