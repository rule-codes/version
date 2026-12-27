#if Parser && Calendar
    import Byte
    import Ordinal
    import Version_Calendar
    import Tagged
    import Testing
    import Text
    import Calendar_Gregorian

    extension Version.Calendar {
        @Suite struct `Calendar version` {
        }
    }

    extension Version.Calendar.`Calendar version` {
        @Suite struct `Construction` {}

        @Suite struct `Comparison` {}

        @Suite struct `Round trip` {}

        @Suite struct `Rejection` {}
    }

    extension Version.Calendar.`Calendar version`.`Construction` {
        @Test
        func `Parses year-only`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "2026")
            guard case .yearOnly(let year, let modifier) = v else {
                Issue.record("expected yearOnly case")
                return
            }
            #expect(year.rawValue == 2026)
            #expect(modifier == nil)
        }

        @Test
        func `Parses year-month`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "24.04")
            guard case .yearMonth(let year, let month, _) = v else {
                Issue.record("expected yearMonth case")
                return
            }
            #expect(year.rawValue == 24)
            #expect(month.rawValue == 4)
        }

        @Test
        func `Parses full form`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "2026.05.13")
            guard case .full(let year, let month, let micro, _) = v else {
                Issue.record("expected full case")
                return
            }
            #expect(year.rawValue == 2026)
            #expect(month.rawValue == 5)
            #expect(micro.underlying == 13)
        }

        @Test
        func `Parses with modifier`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "2026.05.13-rc1")
            guard case .full(_, _, _, let modifier) = v else {
                Issue.record("expected full case")
                return
            }
            #expect(modifier == "rc1")
        }
    }

    extension Version.Calendar.`Calendar version`.`Comparison` {
        @Test
        func `Newer year is greater`() throws(Version.Calendar.Error) {
            let a = try Version.Calendar(parsing: "2025.12")
            let b = try Version.Calendar(parsing: "2026.01")
            #expect(a < b)
        }

        @Test
        func `Modifier-bearing orders lower than modifier-free`() throws(Version.Calendar.Error) {
            let pre = try Version.Calendar(parsing: "2026.05.13-rc1")
            let release = try Version.Calendar(parsing: "2026.05.13")
            #expect(pre < release)
        }

        @Test
        func `Precision breaks numeric ties`() throws(Version.Calendar.Error) {
            let yearMonth = try Version.Calendar(parsing: "2026.05")
            let full = try Version.Calendar(parsing: "2026.05.0")

            #expect(yearMonth < full)
            #expect(!(full < yearMonth))

            #expect(yearMonth != full)
        }
    }

    extension Version.Calendar.`Calendar version`.`Round trip` {
        @Test
        func `Year-only round-trips`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "2026")
            #expect(v.description == "2026")
        }

        @Test
        func `Full form with modifier round-trips`() throws(Version.Calendar.Error) {
            let v = try Version.Calendar(parsing: "2026.05.13-rc1")
            #expect(v.description == "2026.05.13-rc1")
        }
    }

    extension Version.Calendar.`Calendar version`.`Rejection` {
        @Test
        func `Empty rejected`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "")
            }
        }

        @Test
        func `Non-numeric rejected`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "abc")
            }
        }

        @Test
        func `Empty modifier rejected`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "2026.05.13-")
            }
        }

        @Test
        func `Four numeric components rejected`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "2026.05.13.99")
            }
        }

        @Test
        func `Month out of range (>12) rejected via Calendar::Calendar.Gregorian.Month validation`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "2026.13.01")
            }
        }

        @Test
        func `Month zero rejected via Calendar::Calendar.Gregorian.Month validation`() {
            #expect(throws: Version.Calendar.Error.self) {
                try Version.Calendar(parsing: "2026.00.01")
            }
        }
    }

    extension Version.Calendar.`Calendar version`.`Rejection` {
        @Test(arguments: [
            "\(UInt.max)", "\(UInt(Int.max) + 1)", "2026.\(UInt.max)",
            "2026.09.\(UInt.max)0",
        ])
        func `numeric fields reject overflow without trapping`(_ input: String) {
            #expect(throws: Version.Calendar.Error.self) { try Version.Calendar(parsing: input) }
        }

        @Test(arguments: ["-1", "2026.09-rélease", "2026.09-"])
        func `restricted grammar rejects values outside its wire domain`(_ input: String) {
            #expect(throws: Version.Calendar.Error.self) { try Version.Calendar(parsing: input) }
        }
    }

    extension Version.Calendar.`Calendar version`.`Construction` {
        @Test func `numeric boundaries keep the owners full supported ranges`() throws {
            let input = "\(Int.max).09.\(UInt.max)"
            let value = try Version.Calendar(parsing: input)
            guard case .full(let year, let month, let micro, _) = value else {
                Issue.record("Expected full calendar version")
                return
            }
            #expect(year.rawValue == Int.max)
            #expect(month.rawValue == 9)
            #expect(micro.underlying == UInt.max)
            #expect(value.description == input)
        }
    }

    extension Version.Calendar.`Calendar version`.`Rejection` {
        @Test(
            arguments: [
                ("2026.é", "2026.é", 5, 6),
                ("abc", "abc", 0, 0),
                ("2026.13.01", "2026.13.01", 5, 7),
                ("2026.05-", "2026.05-", 8, 8),
                ("2026.05.13.99", "2026.05.13.99", 10, 13),
            ] as [(String, String, UInt, UInt)]
        )
        func `A refused calendar version reports the text it read and where it went wrong`(_ text: String, _ read: String, _ start: UInt, _ end: UInt) {
            do {
                _ = try Version.Calendar(parsing: text)
                Issue.record("expected throw")
            } catch let error {
                #expect(error.input == read)
                #expect(error.range.start.underlying.rawValue == start)
                #expect(error.range.end.underlying.rawValue == end)
            }
        }
    }

    extension Version.Calendar.`Calendar version`.`Construction` {
        @Test func `A modifier may hold a dash, and the parser leaves what follows the version`() throws(Version.Calendar.Error) {
            var input = Swift::ArraySlice([Byte](utf8: "2026.05-rc-1 next"))
            let version = try Version.Calendar.parser.parse(&input)
            #expect(version.description == "2026.05-rc-1")
            #expect(input.map(\.bitPattern) == Array(" next".utf8))
        }
    }

    extension Version.Calendar.`Calendar version`.`Rejection` {
        @Test(
            arguments: [
                ("x", .invalidCalendarIdentifier(input: "x", identifier: "", range: Self.range(0, 0)), "x"),
                (
                    "\(UInt.max).1",
                    .invalidCalendarIdentifier(
                        input: "\(UInt.max).1",
                        identifier: "\(UInt.max)",
                        range: Self.range(0, UInt("\(UInt.max)".utf8.count))
                    ), ".1"
                ),
                (
                    "2026.\(UInt.max)-a",
                    .invalidCalendarIdentifier(
                        input: "2026.\(UInt.max)-a",
                        identifier: "\(UInt.max)",
                        range: Self.range(5, 5 + UInt("\(UInt.max)".utf8.count))
                    ), "-a"
                ),
                (
                    "2026.5.\(UInt.max)0.1 x",
                    .invalidCalendarIdentifier(
                        input: "2026.5.\(UInt.max)0.1",
                        identifier: "\(UInt.max)0",
                        range: Self.range(7, 8 + UInt("\(UInt.max)".utf8.count))
                    ), ".1 x"
                ),
                ("2026.13.1 x", .invalidMonth(input: "2026.13.1", value: 13, range: Self.range(5, 7)), ".1 x"),
                ("2026.05-!", .emptyModifier(input: "2026.05-", range: Self.range(8, 8)), "!"),
            ] as [(String, Version.Calendar.Error, String)]
        )
        func `Each refusal states its reason, text and range, and leaves the input after what it read`(
            _ text: String,
            _ refusal: Version.Calendar.Error,
            _ rest: String
        ) {
            var input = Swift::ArraySlice([Byte](utf8: text))
            do throws(Version.Calendar.Error) {
                _ = try Version.Calendar.parser.parse(&input)
                Issue.record("expected throw")
            } catch {
                #expect(error == refusal)
                #expect(input.map(\.bitPattern) == Array(rest.utf8))
            }
        }

        @Test
        func `Every refusal gives the text it read and the range it refused`() {
            let range = Self.range(1, 2)
            let refusals: [Version.Calendar.Error] = [
                .nonASCIICharacters(input: "read", range: range),
                .invalidCalendarIdentifier(input: "read", identifier: "", range: range),
                .invalidMonth(input: "read", value: 13, range: range),
                .emptyModifier(input: "read", range: range),
            ]
            for refusal in refusals {
                #expect(refusal.input == "read")
                #expect(refusal.range == range)
            }
        }

        static func range(_ start: UInt, _ end: UInt) -> Text.Range {
            do throws(Text.Range.Error) {
                return try Text.Range(start: .init(Ordinal(start)), end: .init(Ordinal(end)))
            } catch {
                fatalError("\(error)")
            }
        }
    }

    extension Version.Calendar.`Calendar version`.`Comparison` {
        @Test
        func `Modifiers of one release order by their text`() throws(Version.Calendar.Error) {
            let alpha = try Version.Calendar(parsing: "2026.05-alpha")
            let beta = try Version.Calendar(parsing: "2026.05-beta")
            #expect(alpha < beta)
            #expect(!(beta < alpha))
        }
    }
#endif
