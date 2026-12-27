import Testing
import Version

enum `Version.Set.Algebra Tests` {}

extension `Version.Set.Algebra Tests` {
    @Suite struct `Version set algebra preserves normalization and intersection membership` {
        @Test
        func `An empty version set reports that it is empty`() {
            let set: Version.Set<Version.Semantic> = .empty
            #expect(set.isEmpty)
        }

        @Test
        func `Empty-union normalizes to empty`() {
            let set: Version.Set<Version.Semantic> = .union([])
            #expect(set.normalized() == .empty)
        }

        @Test
        func `Singleton union normalizes to the member`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let set: Version.Set<Version.Semantic> = .union([.exact(v)])
            #expect(set.normalized() == .exact(v))
        }

        @Test
        func `Union containing any collapses to any`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let set: Version.Set<Version.Semantic> = .union([.exact(v), .any])
            #expect(set.normalized() == .any)
        }

        @Test
        func `Nested unions flatten`() {
            let v1 = Version.Semantic(major: 1, minor: 0, patch: 0)
            let v2 = Version.Semantic(major: 2, minor: 0, patch: 0)
            let set: Version.Set<Version.Semantic> = .union([
                .union([.exact(v1), .exact(v2)]),
                .exact(Version.Semantic(major: 3, minor: 0, patch: 0)),
            ])
            let normalized = set.normalized()
            guard case .union(let members) = normalized else {
                Issue.record("expected union after normalization")
                return
            }
            #expect(members.count == 3)
        }

        @Test
        func `Empty members are dropped from unions`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let set: Version.Set<Version.Semantic> = .union([.exact(v), .empty, .empty])
            #expect(set.normalized() == .exact(v))
        }

        @Test
        func `Intersecting an exact version with a containing range preserves that exact version`() {
            let v = Version.Semantic(major: 1, minor: 5, patch: 0)
            let range: Version.Set<Version.Semantic> = .range(
                Version.Range(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            )
            let exact: Version.Set<Version.Semantic> = .exact(v)
            let intersected = exact.intersection(range)
            #expect(intersected == .exact(v))
        }

        @Test
        func `Intersection of disjoint exact and range is empty`() {
            let outside = Version.Semantic(major: 2, minor: 5, patch: 0)
            let range: Version.Set<Version.Semantic> = .range(
                Version.Range(Version.Semantic(major: 1, minor: 0, patch: 0)..<Version.Semantic(major: 2, minor: 0, patch: 0))
            )
            let exact: Version.Set<Version.Semantic> = .exact(outside)
            #expect(exact.intersection(range) == .empty)
        }

        @Test
        func `Intersection with any preserves the other side`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let exact: Version.Set<Version.Semantic> = .exact(v)
            #expect(exact.intersection(.any) == .exact(v))
            #expect((.any as Version.Set<Version.Semantic>).intersection(exact) == .exact(v))
        }

        @Test
        func `Union of two exacts at same version normalizes to single exact`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let combined = (Version.Set<Version.Semantic>.exact(v)).union(.exact(v))

            guard case .union(let members) = combined else {
                Issue.record("expected union")
                return
            }
            #expect(members.count == 2)
            #expect(combined.contains(v))
        }

        @Test
        func `Intersection with any normalizes the other side`() {
            let v = Version.Semantic(major: 1, minor: 0, patch: 0)
            let unnormalized: Version.Set<Version.Semantic> = .union([.empty, .exact(v)])
            let any: Version.Set<Version.Semantic> = .any
            #expect(any.intersection(unnormalized) == .exact(v))
            #expect(unnormalized.intersection(.any) == .exact(v))
        }

        @Test
        func `Intersecting a union with a range keeps what each member shares with it, on either side`() {
            func at(_ major: UInt) -> Version.Semantic { Version.Semantic(major: .init(major), minor: 0, patch: 0) }
            let union: Version.Set<Version.Semantic> = .union([.exact(at(1)), .range(Version.Range(at(3)..<at(6))), .exact(at(9))])
            let range: Version.Set<Version.Semantic> = .range(Version.Range(at(1)..<at(5)))
            let shared: Version.Set<Version.Semantic> = .union([.exact(at(1)), .range(Version.Range(at(3)..<at(5)))])
            #expect(union.intersection(range) == shared)
            #expect(range.intersection(union) == shared)
        }

        static let sets: [Version.Set<Swift::Int>] = {
            let plain: [Version.Set<Swift::Int>] = [
                .empty, .any, .exact(1), .exact(3), .range(Version.Range(1..<3)), .range(Version.Range(lower: .exclusive(3), upper: .inclusive(1))),
            ]
            return plain + plain.flatMap { one in plain.map { .union([one, $0]) } } + [.union([]), .union([.union([.exact(1), .exact(3)]), .empty])]
        }()

        static func members(_ set: Version.Set<Swift::Int>) -> [Swift::Int] {
            (0...4).filter(set.contains)
        }

        @Test
        func `A set is empty exactly when no value lies in it, and its normal form holds the same values`() {
            for set in Self.sets {
                #expect(set.isEmpty == Self.members(set).isEmpty, "\(set)")
                #expect(Self.members(set.normalized()) == Self.members(set), "\(set)")
                #expect((set.normalized() == .empty) == set.isEmpty, "\(set)")
            }
        }

        @Test
        func `A union and an intersection hold the values of either set and of both`() {
            for one in Self.sets {
                for other in Self.sets {
                    let either = (0...4).filter { one.contains($0) || other.contains($0) }
                    let both = (0...4).filter { one.contains($0) && other.contains($0) }
                    #expect(Self.members(one.union(other)) == either, "\(one) \(other)")
                    #expect(Self.members(one.intersection(other)) == both, "\(one) \(other)")
                    #expect((one.intersection(other) == .empty) == both.isEmpty, "\(one) \(other)")
                }
            }
        }
    }
}
