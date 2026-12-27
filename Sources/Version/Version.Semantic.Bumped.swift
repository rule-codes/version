extension Version.Semantic {

    @frozen public struct Bumped {
        @usableFromInline
        let base: Version.Semantic

        @inlinable
        package init(_ base: Version.Semantic) {
            self.base = base
        }
    }

    @inlinable
    public var bumped: Bumped {
        Bumped(self)
    }
}

extension Version.Semantic.Bumped {

    @inlinable
    public var major: Version.Semantic? {
        Self.next(self.base.major.underlying).map {
            Version.Semantic(major: .init($0), minor: 0, patch: 0)
        }
    }

    @inlinable
    public var minor: Version.Semantic? {
        Self.next(self.base.minor.underlying).map {
            Version.Semantic(major: self.base.major, minor: .init($0), patch: 0)
        }
    }

    @inlinable
    public var patch: Version.Semantic? {
        Self.next(self.base.patch.underlying).map {
            Version.Semantic(major: self.base.major, minor: self.base.minor, patch: .init($0))
        }
    }

    @usableFromInline
    static func next(_ component: Swift::UInt) -> Swift::UInt? {
        let (next, overflow) = component.addingReportingOverflow(1)
        return overflow ? nil : next
    }
}

extension Version.Semantic.Bumped: Swift.Equatable {}
extension Version.Semantic.Bumped: Swift.Hashable {}
