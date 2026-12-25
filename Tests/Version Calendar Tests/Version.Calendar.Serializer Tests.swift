#if Serializer && Calendar
    import Byte
    import Serializer
    import Testing
    import Version_Calendar

    @Suite struct `Version.Calendar.Serializer Tests` {
        @Test func `calendar serializer appends canonical UTF 8 without replacing prefix`() throws {
            let value = Version.Calendar.full(
                year: -1,
                month: try Calendar::Calendar.Gregorian.Month(9),
                micro: .init(UInt.max),
                modifier: "rélease"
            )
            var bytes = [Byte(bitPattern: 0x7C)]
            Version.Calendar.Serializer().serialize(value, into: &bytes)
            #expect(bytes.map(\.bitPattern) == Array("|-1.09.\(UInt.max)-rélease".utf8))
            Version.Calendar.Serializer().serialize(.yearOnly(year: 2026), into: &bytes)
            #expect(bytes.map(\.bitPattern) == Array("|-1.09.\(UInt.max)-rélease2026".utf8))
        }
    }
#endif
