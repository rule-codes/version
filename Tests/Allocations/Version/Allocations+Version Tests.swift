#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Testing
    import Version

    extension Allocations {
        static let invalid = "a"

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
        func `Tools init parsing an invalid text by hand`() {
            Self.record("Version.Tools.init(parsing:)", expected: 2) {
                Benchmark.consume(Version.Tools(parsing: Self.invalid))
            }
        }
    }
#endif
