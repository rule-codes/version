import Testing
import Version

private struct Seeded: Swift.RandomNumberGenerator {
    var state: UInt64

    mutating func next() -> UInt64 {
        state &+= 0x9E37_79B9_7F4A_7C15
        var mixed = state
        mixed = (mixed ^ (mixed >> 30)) &* 0xBF58_476D_1CE4_E5B9
        mixed = (mixed ^ (mixed >> 27)) &* 0x94D0_49BB_1331_11EB
        return mixed ^ (mixed >> 31)
    }
}

private func digits(_ length: Int, using generator: inout Seeded) -> String {
    let first = String(Int.random(in: 1...9, using: &generator))
    return (1..<length).reduce(into: first) { text, _ in
        text += String(Int.random(in: 0...9, using: &generator))
    }
}

private func release(_ identifiers: [Version.Semantic.Identifier]) -> Version.Semantic {
    Version.Semantic(major: 1, minor: 0, patch: 0, prerelease: identifiers)
}

#if Parser
    @Suite
    struct `Version.Semantic.Identifier.Number Tests` {
        @Test(arguments: [19, 20, 21, 200])
        func `A numeric identifier of any length is read and written back as it was`(length: Int) throws {
            var generator = Seeded(state: UInt64(length))
            let text = "1.0.0-" + digits(length, using: &generator) + "+" + digits(length, using: &generator)
            let version = try #require(Version.Semantic(parsing: text))
            #expect(version.description == text)
        }

        @Test
        func `Identifiers around the greatest unsigned integer compare by value`() throws {
            let texts = ["\(UInt.max - 1)", "\(UInt.max)", "18446744073709551616", "18446744073709551617", "100000000000000000000"]
            let numbers = try texts.map { try #require(Version.Semantic.Identifier.Number($0)) }
            #expect(numbers == numbers.sorted())
            #expect(numbers.map(\.description) == texts)
            #expect(numbers[0].value == UInt.max - 1)
            #expect(numbers[1].value == UInt.max)
            #expect(numbers[2].value == nil)
        }

        @Test
        func `Equal values are equal and hash alike, however they were made`() {
            let parsed = Version.Semantic(parsing: "1.0.0-7")
            let made = release([.numeric(7)])
            #expect(parsed == made)
            #expect(parsed?.hashValue == made.hashValue)
            #expect(Set([Version.Semantic.Identifier.Number(7), Version.Semantic.Identifier.Number("7")]).count == 1)
        }

        @Test(arguments: ["", "00", "01", "1a", "-1", " 1", "\u{0661}"])
        func `Text that is no number without a leading zero is refused`(text: String) {
            #expect(Version.Semantic.Identifier.Number(text) == nil)
        }

        @Test
        func `A leading zero is refused in a long identifier`() {
            #expect(Version.Semantic(parsing: "1.0.0-0\(UInt.max)0") == nil)
            #expect(Version.Semantic(parsing: "1.0.0-0") != nil)
        }

        @Test
        func `A core number beyond the greatest unsigned integer is refused`() {
            #expect(Version.Semantic(parsing: "1.\(UInt.max)0.0") == nil)
            #expect(Version.Semantic(parsing: "1.\(UInt.max).0") != nil)
        }

        @Test
        func `The precedence list of section 11 holds`() throws {
            let texts = [
                "1.0.0-alpha", "1.0.0-alpha.1", "1.0.0-alpha.beta", "1.0.0-beta", "1.0.0-beta.2",
                "1.0.0-beta.11", "1.0.0-rc.1", "1.0.0", "2.0.0", "2.1.0", "2.1.1",
            ]
            let versions = try texts.map { try #require(Version.Semantic(parsing: $0)) }
            for low in versions.indices {
                for high in versions.indices {
                    #expect((versions[low] < versions[high]) == (low < high))
                }
            }
        }

        @Test
        func `Seeded random identifiers are totally ordered as their values are`() throws {
            var generator = Seeded(state: 11)
            var texts: [String] = []
            for _ in 0..<60 {
                texts.append(digits(Int.random(in: 1...25, using: &generator), using: &generator))
            }
            texts.append(contentsOf: ["0", "a", "A", "-", "alpha"])
            let identifiers: [Version.Semantic.Identifier] = texts.map {
                Version.Semantic.Identifier.Number($0).map { .numeric($0) } ?? .alphanumeric($0)
            }
            let sorted = identifiers.sorted()
            for low in sorted.indices {
                for high in sorted.indices {
                    #expect((sorted[low] < sorted[high]) == (sorted[low] != sorted[high] && low < high))
                    #expect((sorted[low] == sorted[high]) == !(sorted[low] < sorted[high] || sorted[high] < sorted[low]))
                }
            }
            let numbers = texts.compactMap { Version.Semantic.Identifier.Number($0) }.sorted()
            let expected = numbers.map(\.description).sorted { ($0.count, $0) < ($1.count, $1) }
            #expect(numbers.map(\.description) == expected)
        }
    }
#endif
