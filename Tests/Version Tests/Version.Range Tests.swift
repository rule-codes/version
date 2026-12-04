import Testing
import Version

enum `Version.Range Tests` {}

extension `Version.Range Tests` {
    @Suite struct `Version ranges include exactly the versions permitted by their bounds` {
        @Test
        func `Unbounded range contains every version`() {
            let range: Version.Range<Version.Semantic> = .all
            #expect(range.contains(Version.Semantic(major: 0, minor: 0, patch: 0)))
            #expect(range.contains(Version.Semantic(major: 999, minor: 999, patch: 999)))
        }

        @Test
        func `Exact range contains only the exact version`() {
            let target = Version.Semantic(major: 1, minor: 2, patch: 3)
            let range: Version.Range<Version.Semantic> = .exact(target)
            #expect(range.contains(target))
            #expect(!range.contains(Version.Semantic(major: 1, minor: 2, patch: 2)))
            #expect(!range.contains(Version.Semantic(major: 1, minor: 2, patch: 4)))
        }

        @Test
        func `Inclusive lower / exclusive upper is half-open`() {
            let range = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 1, minor: 0, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 2, minor: 0, patch: 0))
            )
            #expect(range.contains(Version.Semantic(major: 1, minor: 0, patch: 0)))
            #expect(range.contains(Version.Semantic(major: 1, minor: 99, patch: 99)))
            #expect(!range.contains(Version.Semantic(major: 2, minor: 0, patch: 0)))
            #expect(!range.contains(Version.Semantic(major: 0, minor: 99, patch: 99)))
        }

        @Test
        func `Exclusive lower excludes the lower bound itself`() {
            let range = Version.Range<Version.Semantic>(
                lower: .exclusive(Version.Semantic(major: 1, minor: 0, patch: 0)),
                upper: .unbounded
            )
            #expect(!range.contains(Version.Semantic(major: 1, minor: 0, patch: 0)))
            #expect(range.contains(Version.Semantic(major: 1, minor: 0, patch: 1)))
        }

        @Test
        func `A next major version range includes its start and excludes the next major version`() {
            let range: Version.Range<Version.Semantic> = Version.Range(Version.Semantic(major: 1, minor: 2, patch: 3)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            #expect(range.contains(Version.Semantic(major: 1, minor: 2, patch: 3)))
            #expect(range.contains(Version.Semantic(major: 1, minor: 99, patch: 99)))
            #expect(!range.contains(Version.Semantic(major: 2, minor: 0, patch: 0)))
            #expect(!range.contains(Version.Semantic(major: 1, minor: 2, patch: 2)))
        }

        @Test
        func `A next minor version range includes its start and excludes the next minor version`() {
            let range: Version.Range<Version.Semantic> = Version.Range(Version.Semantic(major: 1, minor: 2, patch: 3)..<Version.Semantic(major: 1, minor: 3, patch: 0))
            #expect(range.contains(Version.Semantic(major: 1, minor: 2, patch: 3)))
            #expect(range.contains(Version.Semantic(major: 1, minor: 2, patch: 99)))
            #expect(!range.contains(Version.Semantic(major: 1, minor: 3, patch: 0)))
            #expect(!range.contains(Version.Semantic(major: 1, minor: 2, patch: 2)))
        }
    }
}
