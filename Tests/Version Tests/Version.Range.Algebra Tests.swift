import Testing
import Version

enum `Version.Range.Algebra Tests` {}

extension `Version.Range.Algebra Tests` {
    @Suite struct `Version range algebra preserves intersections emptiness and containment` {
        @Test
        func `Unbounded range is not empty`() {
            let range: Version.Range<Version.Semantic> = .all
            #expect(!range.isEmpty)
        }

        @Test
        func `Crossed bounds are empty`() {
            let range = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 2, minor: 0, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 1, minor: 0, patch: 0))
            )
            #expect(range.isEmpty)
        }

        @Test
        func `Equal bounds, both inclusive, are non-empty singletons`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let range = Version.Range<Version.Semantic>(
                lower: .inclusive(v),
                upper: .inclusive(v)
            )
            #expect(!range.isEmpty)
        }

        @Test
        func `Equal bounds with one exclusive are empty`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let range = Version.Range<Version.Semantic>(
                lower: .inclusive(v),
                upper: .exclusive(v)
            )
            #expect(range.isEmpty)
        }

        @Test
        func `Overlapping version ranges intersect at their shared bounds`() {
            let a = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 1, minor: 0, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 2, minor: 0, patch: 0))
            )
            let b = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 1, minor: 5, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 3, minor: 0, patch: 0))
            )
            let intersected = a.intersection(b)

            #expect(intersected.contains(Version.Semantic(major: 1, minor: 5, patch: 0)))
            #expect(intersected.contains(Version.Semantic(major: 1, minor: 99, patch: 99)))
            #expect(!intersected.contains(Version.Semantic(major: 1, minor: 4, patch: 99)))
            #expect(!intersected.contains(Version.Semantic(major: 2, minor: 0, patch: 0)))
        }

        @Test
        func `Disjoint ranges intersect to empty`() {
            let a = Version.Range<Version.Semantic>(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            let b = Version.Range<Version.Semantic>(Version.Semantic(major: 3, minor: 0, patch: 0)..<Version.Semantic(major: 4, minor: 0, patch: 0))

            let shared = a.intersection(b)
            #expect(shared.isEmpty)
            #expect(!a.overlaps(b))
        }

        @Test
        func `A next major version range is strictly contained within a wider version interval`() {
            let inner = Version.Range<Version.Semantic>(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            let outer = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 1, minor: 0, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 3, minor: 0, patch: 0))
            )
            #expect(inner.isSubset(of: outer))
            #expect(outer.isSuperset(of: inner))
            #expect(outer.contains(inner))
            #expect(!inner.contains(outer))
        }

        @Test
        func `Identical ranges are mutual subsets`() {
            let r = Version.Range<Version.Semantic>(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            #expect(r.isSubset(of: r))
            #expect(r.isSuperset(of: r))
            #expect(r.contains(r))
        }

        @Test
        func `Empty range is subset of every range`() {
            let empty = Version.Range<Version.Semantic>(
                lower: .inclusive(Version.Semantic(major: 2, minor: 0, patch: 0)),
                upper: .exclusive(Version.Semantic(major: 1, minor: 0, patch: 0))
            )
            let any: Version.Range<Version.Semantic> = .all
            let caret = Version.Range<Version.Semantic>(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            #expect(empty.isSubset(of: any))
            #expect(empty.isSubset(of: caret))
            #expect(empty.isSubset(of: empty))
        }

        @Test
        func `Unbounded is superset of any bounded range`() {
            let any: Version.Range<Version.Semantic> = .all
            let caret = Version.Range<Version.Semantic>(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            #expect(any.isSuperset(of: caret))
            #expect(caret.isSubset(of: any))
            #expect(!any.isSubset(of: caret))
        }

        @Test
        func `Inclusive vs exclusive boundary distinguishes coverage`() {
            let one = Version.Semantic(major: 1, minor: 0, patch: 0)
            let two = Version.Semantic(major: 2, minor: 0, patch: 0)

            let halfOpen = Version.Range<Version.Semantic>(
                lower: .inclusive(one),
                upper: .exclusive(two)
            )

            let openClosed = Version.Range<Version.Semantic>(
                lower: .exclusive(one),
                upper: .inclusive(two)
            )

            #expect(!halfOpen.isSubset(of: openClosed))
            #expect(!openClosed.isSubset(of: halfOpen))
        }

        static let bounds: [Version.Range<Swift::Int>.Bound] =
            [.unbounded] + [0, 2, 4].flatMap { [.inclusive($0), .exclusive($0)] }

        static let ranges: [Version.Range<Swift::Int>] =
            bounds.flatMap { lower in bounds.map { Version.Range(lower: lower, upper: $0) } }

        static func members(_ range: Version.Range<Swift::Int>) -> [Swift::Int] {
            (-1...5).filter(range.contains)
        }

        @Test
        func `A range is empty exactly when no value lies in it`() {
            for range in Self.ranges {
                #expect(range.isEmpty == Self.members(range).isEmpty, "\(range)")
            }
        }

        @Test
        func `An intersection holds exactly the values both ranges hold`() {
            for one in Self.ranges {
                for other in Self.ranges {
                    let shared = Self.members(one).filter(other.contains)
                    #expect(Self.members(one.intersection(other)) == shared, "\(one) \(other)")
                    #expect(one.overlaps(other) == !shared.isEmpty, "\(one) \(other)")
                }
            }
        }

        @Test
        func `A range is a subset exactly when the other holds all its values`() {
            for one in Self.ranges {
                for other in Self.ranges {
                    let held = Self.members(one).allSatisfy(other.contains)
                    #expect(one.isSubset(of: other) == held, "\(one) \(other)")
                    #expect(other.isSuperset(of: one) == held, "\(one) \(other)")
                    #expect(other.contains(one) == held, "\(one) \(other)")
                }
            }
        }
    }
}
