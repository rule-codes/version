import Testing
import Version

enum `Version.Semantic.Bumped Tests` {}

extension `Version.Semantic.Bumped Tests` {
    @Suite struct `Semantic version bumps update components and discard prerelease metadata` {
        @Test
        func `Major bump zeros minor and patch`() throws {
            let v = Version.Semantic(major: 1, minor: 2, patch: 3)
            let bumped = try #require(v.bumped.major)
            #expect(bumped.major.underlying == 2)
            #expect(bumped.minor.underlying == 0)
            #expect(bumped.patch.underlying == 0)
        }

        @Test
        func `Minor bump zeros patch, preserves major`() throws {
            let v = Version.Semantic(major: 1, minor: 2, patch: 3)
            let bumped = try #require(v.bumped.minor)
            #expect(bumped.major.underlying == 1)
            #expect(bumped.minor.underlying == 3)
            #expect(bumped.patch.underlying == 0)
        }

        @Test
        func `Patch bump preserves major and minor`() throws {
            let v = Version.Semantic(major: 1, minor: 2, patch: 3)
            let bumped = try #require(v.bumped.patch)
            #expect(bumped.major.underlying == 1)
            #expect(bumped.minor.underlying == 2)
            #expect(bumped.patch.underlying == 4)
        }

        @Test
        func `Bumping drops pre-release and build metadata`() throws {
            let v = Version.Semantic(
                major: 1,
                minor: 2,
                patch: 3,
                prerelease: [.alphanumeric("rc"), .numeric(1)],
                build: ["build", "42"]
            )
            let bumped = try #require(v.bumped.patch)
            #expect(bumped.prerelease.isEmpty)
            #expect(bumped.build.isEmpty)
            #expect(bumped.description == "1.2.4")
        }

        @Test
        func `A component at UInt.max has no next version`() {
            let greatest = Version.Semantic(major: .init(.max), minor: .init(.max), patch: .init(.max))
            #expect(greatest.bumped.major == nil)
            #expect(greatest.bumped.minor == nil)
            #expect(greatest.bumped.patch == nil)
        }

        @Test
        func `Bumping below UInt.max succeeds`() {
            let v = Version.Semantic(major: .init(.max - 1), minor: .init(.max - 1), patch: .init(.max - 1))
            #expect(v.bumped.patch?.patch.underlying == .max)
            #expect(v.bumped.minor?.minor.underlying == .max)
            #expect(v.bumped.major?.major.underlying == .max)
        }

        @Test
        func `Bumping is total ordering: bumped > self`() throws {
            let v = Version.Semantic(major: 1, minor: 2, patch: 3)
            let patch = try #require(v.bumped.patch)
            let minor = try #require(v.bumped.minor)
            let major = try #require(v.bumped.major)
            #expect(patch > v)
            #expect(minor > patch)
            #expect(major > minor)
        }
    }
}
