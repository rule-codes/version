public import Tagged

extension Version {

    public struct Semantic: Swift::Sendable, Swift::Hashable, Swift::Comparable, Swift::CustomStringConvertible {

        public let major: Major.Value

        public let minor: Minor.Value

        public let patch: Patch.Value

        /// The pre-release identifiers after `-`, such as `rc` and `1` in `1.0.0-rc.1`.
        public let prerelease: [Identifier]

        /// The build metadata identifiers after `+`, such as `001` in `1.0.0+001`.
        public let build: [Swift::String]

        public init(
            major: Major.Value,
            minor: Minor.Value,
            patch: Patch.Value,
            prerelease: [Identifier] = [],
            build: [Swift::String] = []
        ) {
            self.major = major
            self.minor = minor
            self.patch = patch
            self.prerelease = prerelease
            self.build = build
        }

    }
}

extension Version.Semantic {
    public var description: Swift::String {
        var value = "\(major.underlying).\(minor.underlying).\(patch.underlying)"
        if !prerelease.isEmpty {
            value +=
                "-"
                + prerelease.map { identifier in
                    switch identifier {
                    case .numeric(let number): return Swift::String(number)
                    case .alphanumeric(let text): return text
                    }
                }.joined(separator: ".")
        }
        if !build.isEmpty {
            value += "+" + build.joined(separator: ".")
        }
        return value
    }

    public static func == (lhs: Self, rhs: Self) -> Bool {
        lhs.major == rhs.major
            && lhs.minor == rhs.minor
            && lhs.patch == rhs.patch
            && lhs.prerelease == rhs.prerelease
    }

    public func hash(into hasher: inout Swift::Hasher) {
        hasher.combine(self.major)
        hasher.combine(self.minor)
        hasher.combine(self.patch)
        hasher.combine(self.prerelease)
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        if lhs.major != rhs.major { return lhs.major < rhs.major }
        if lhs.minor != rhs.minor { return lhs.minor < rhs.minor }
        if lhs.patch != rhs.patch { return lhs.patch < rhs.patch }

        switch (lhs.prerelease.isEmpty, rhs.prerelease.isEmpty) {
        case (true, true): return false

        case (true, false): return false

        case (false, true): return true

        case (false, false):
            return Self.compareIdentifiers(lhs.prerelease, rhs.prerelease)
        }
    }

    private static func compareIdentifiers(_ lhs: [Identifier], _ rhs: [Identifier]) -> Bool {
        for (l, r) in zip(lhs, rhs) {
            if l == r { continue }
            return l < r
        }

        return lhs.count < rhs.count
    }
}

#if Parser

    import Byte
    import Parser

    extension Version.Semantic {

        @inlinable
        public static var parser: Version.Semantic.Parser { Version.Semantic.Parser() }

        /// The version `text` spells in full, or nil: `1.0` isn't semantic.
        public init?(parsing text: Swift::String) {
            var input = Swift::ArraySlice(text.utf8.map(Byte.init(bitPattern:)))
            do throws(Version.Semantic.Parser.Error) {
                let parsed = try Version.Semantic.parser.parse(&input)
                guard input.isEmpty else { return nil }
                self = parsed
            } catch {
                return nil
            }
        }
    }
#endif
