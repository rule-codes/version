import Testing
import Version

extension `Version.Semantic Tests` {
    @Suite struct `Semantic versions preserve representation and compare semantic precedence` {
        @Test
        func `Component initializer retains the semantic representation`() {
            let version = Version.Semantic(
                major: 1,
                minor: 2,
                patch: 3,
                prerelease: [.alphanumeric("rc"), .numeric(1)],
                build: ["build", "42"]
            )
            #expect(version.description == "1.2.3-rc.1+build.42")
        }

        @Test
        func `Build metadata is excluded from semantic equality and hashing`() {
            let lhs = Version.Semantic(
                major: 1,
                minor: 0,
                patch: 0,
                build: ["a"]
            )
            let rhs = Version.Semantic(
                major: 1,
                minor: 0,
                patch: 0,
                build: ["b"]
            )
            #expect(lhs == rhs)
            #expect(lhs.hashValue == rhs.hashValue)
        }

        @Test
        func `Prerelease identifiers determine precedence`() {
            let prerelease = Version.Semantic(
                major: 1,
                minor: 0,
                patch: 0,
                prerelease: [.alphanumeric("rc"), .numeric(1)]
            )
            let release = Version.Semantic(major: 1, minor: 0, patch: 0)
            #expect(prerelease < release)
        }

        @Test
        func `Prerelease precedence follows the order SemVer 2.0.0 section 11 gives`() {
            let ordered: [[Version.Semantic.Identifier]] = [
                [.alphanumeric("alpha")],
                [.alphanumeric("alpha"), .numeric(1)],
                [.alphanumeric("alpha"), .alphanumeric("beta")],
                [.alphanumeric("beta")],
                [.alphanumeric("beta"), .numeric(2)],
                [.alphanumeric("beta"), .numeric(11)],
                [.alphanumeric("rc"), .numeric(1)],
                [],
            ]
            let versions = ordered.map { Version.Semantic(major: 1, minor: 0, patch: 0, prerelease: $0) }
            for (left, lhs) in versions.enumerated() {
                for (right, rhs) in versions.enumerated() {
                    #expect((lhs < rhs) == (left < right))
                }
            }
        }
    }
}
