#if Parser
    public import Byte
    public import Parser
    internal import Text

    extension Version.Semantic {

        @frozen public struct Parser {

            @inlinable
            public init() {}
        }
    }

    extension Version.Semantic.Parser: Parsing {

        public typealias Output = Version.Semantic
        public typealias Failure = Version.Semantic.Parser.Error

        public func parse(_ input: inout ArraySlice<Byte>) throws(Failure) -> Output {
            var scanner = Version.Scanner(input)
            defer { input = scanner.rest }

            let major = try Self.parseCoreNumber(&scanner)
            try Self.consumeDot(&scanner)
            let minor = try Self.parseCoreNumber(&scanner)
            try Self.consumeDot(&scanner)
            let patch = try Self.parseCoreNumber(&scanner)
            let prerelease =
                scanner.take(0x2D)
                ? try Self.parseIdentifiers(&scanner, empty: Failure.emptyPreReleaseIdentifier, as: Self.prereleaseIdentifier) : []
            let build =
                scanner.take(0x2B)
                ? try Self.parseIdentifiers(&scanner, empty: Failure.emptyBuildMetadataIdentifier) {
                    _,
                    run in Version.Scanner.string(run)
                } : []

            return Version.Semantic(
                major: .init(major),
                minor: .init(minor),
                patch: .init(patch),
                prerelease: prerelease,
                build: build
            )
        }

        static func original(_ scanner: Version.Scanner) -> Swift::String {
            Version.Scanner.string(scanner.text.prefix(while: Self.isSemVerByte))
        }

        static func parseCoreNumber(_ scanner: inout Version.Scanner) throws(Failure) -> Swift::UInt {
            let digits = scanner.rest.prefix(while: Version.Scanner.isDigit)
            guard let first = digits.first, first.bitPattern != 0x30 || digits.count == 1 else {
                throw .invalidVersionCoreIdentifier(
                    input: Self.original(scanner),
                    identifier: Version.Scanner.string(digits),
                    range: scanner.range(of: digits)
                )
            }
            guard let value = Version.Scanner.value(of: digits) else {
                throw .overflowingVersionCoreIdentifier(
                    input: Self.original(scanner),
                    identifier: Version.Scanner.string(digits),
                    range: scanner.range(of: digits)
                )
            }
            scanner.take(digits)
            return value
        }

        static func consumeDot(_ scanner: inout Version.Scanner) throws(Failure) {
            guard scanner.take(0x2E) else {
                let original = Self.original(scanner)
                throw .invalidVersionCoreIdentifierCount(
                    input: original,
                    found: Self.countCoreParts(in: original),
                    range: scanner.range(of: [])
                )
            }
        }

        static func countCoreParts(in original: Swift::String) -> Swift::Int {
            var count = 1
            for byte in original.utf8 {
                if byte == 0x2D || byte == 0x2B { break }
                if byte == 0x2E { count += 1 }
            }
            return count
        }

        static func parseIdentifiers<Identifier>(
            _ scanner: inout Version.Scanner,
            empty: (Swift::String, Text.Range) -> Failure,
            as identifier: (Version.Scanner, ArraySlice<Byte>) throws(Failure) -> Identifier
        ) throws(Failure) -> [Identifier] {
            var identifiers: [Identifier] = []
            identifiers.reserveCapacity(
                1 &+ scanner.rest.prefix { Self.isSemVerByte($0) && $0.bitPattern != 0x2B }.count { $0.bitPattern == 0x2E }
            )
            repeat {
                let run = scanner.rest.prefix(while: Self.isIdentifierByte)
                guard !run.isEmpty else {
                    throw empty(Self.original(scanner), scanner.range(of: run))
                }
                identifiers.append(try identifier(scanner, run))
                scanner.take(run)
            } while scanner.take(0x2E)
            return identifiers
        }

        static func prereleaseIdentifier(
            _ scanner: Version.Scanner,
            _ run: ArraySlice<Byte>
        ) throws(Failure) -> Version.Semantic.Identifier {
            let text = Version.Scanner.string(run)
            if let number = Version.Semantic.Identifier.Number(text) { return .numeric(number) }
            guard !run.allSatisfy(Version.Scanner.isDigit) else {
                throw .leadingZeroInNumericPreReleaseIdentifier(
                    input: Self.original(scanner),
                    identifier: text,
                    range: scanner.range(of: run)
                )
            }
            return .alphanumeric(text)
        }

        static func isSemVerByte(_ byte: Byte) -> Swift::Bool {
            Self.isIdentifierByte(byte) || byte.bitPattern == 0x2E || byte.bitPattern == 0x2B
        }

        static func isIdentifierByte(_ byte: Byte) -> Swift::Bool {
            let value = byte.bitPattern
            return Version.Scanner.isDigit(byte)
                || (0x41...0x5A).contains(value)
                || (0x61...0x7A).contains(value)
                || value == 0x2D
        }
    }

    extension Version.Semantic.Parser: Swift.Equatable {}
    extension Version.Semantic.Parser: Swift.Hashable {}
#endif
