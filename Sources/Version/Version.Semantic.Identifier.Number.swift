extension Version.Semantic.Identifier {

    @frozen public struct Number: Swift::Hashable, Swift::Comparable, Swift::LosslessStringConvertible, Swift::Sendable {

        public let description: Swift::String

        public init(_ value: Swift::UInt) {
            self.description = Swift::String(value)
        }

        public init?(_ description: Swift::String) {
            let digits = description.utf8
            guard let first = digits.first,
                digits.allSatisfy({ (0x30...0x39).contains($0) }),
                first != 0x30 || digits.count == 1
            else { return nil }
            self.description = description
        }
    }
}

extension Version.Semantic.Identifier.Number: Swift::ExpressibleByIntegerLiteral {

    public init(integerLiteral value: Swift::UInt) {
        self.init(value)
    }
}

extension Version.Semantic.Identifier.Number {

    public var value: Swift::UInt? {
        Swift::UInt(description)
    }

    public static func < (lhs: Self, rhs: Self) -> Bool {
        let left = lhs.description.utf8
        let right = rhs.description.utf8
        guard left.count == right.count else { return left.count < right.count }
        return left.lexicographicallyPrecedes(right)
    }
}
