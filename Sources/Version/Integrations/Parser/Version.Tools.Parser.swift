#if Parser
    public import Byte
    public import Parser

    extension Version.Tools {

        @frozen public struct Parser {

            @inlinable
            public init() {}
        }
    }

    extension Version.Tools.Parser: Parsing {

        public typealias Output = Version.Tools
        public typealias Failure = Version.Tools.Parser.Error

        public func parse(_ input: inout ArraySlice<Byte>) throws(Failure) -> Output {
            var scanner = Version.Scanner(input)
            defer { input = scanner.rest }

            let major = try Self.parseNumber(&scanner)
            guard scanner.take(0x2E) else {
                throw .invalidToolsVersionIdentifierCount(
                    input: Self.original(scanner),
                    range: scanner.range(of: [])
                )
            }
            let minor = try Self.parseNumber(&scanner)
            let patch = scanner.take(0x2E) ? try Self.parseNumber(&scanner) : nil

            return Version.Tools(
                major: .init(major),
                minor: .init(minor),
                patch: patch.map { .init($0) }
            )
        }

        static func original(_ scanner: Version.Scanner) -> Swift::String {
            Version.Scanner.string(
                scanner.text.prefix { Version.Scanner.isDigit($0) || $0.bitPattern == 0x2E }
            )
        }

        static func parseNumber(_ scanner: inout Version.Scanner) throws(Failure) -> Swift::UInt {
            let digits = scanner.rest.prefix(while: Version.Scanner.isDigit)
            guard let first = digits.first, first.bitPattern != 0x30 || digits.count == 1,
                let value = Version.Scanner.value(of: digits)
            else {
                throw .invalidToolsVersionIdentifier(
                    input: Self.original(scanner),
                    identifier: Version.Scanner.string(digits),
                    range: scanner.range(of: digits)
                )
            }
            scanner.take(digits)
            return value
        }
    }

    extension Version.Tools.Parser: Swift.Equatable {}
    extension Version.Tools.Parser: Swift.Hashable {}
#endif
