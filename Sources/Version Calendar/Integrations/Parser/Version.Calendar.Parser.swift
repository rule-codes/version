#if Parser && Calendar

    import ASCII
    public import Byte
    import Checkpoint
    public import Cursor
    public import Iterator
    public import Parser
    public import Version
    internal import Tagged
    import Text
    internal import Calendar_Gregorian

    extension Version.Calendar {

        @frozen public struct Parser<Input: Cursor.`Protocol`>
        where Input.Element == Byte, Input.Failure == Never {

            @inlinable
            public init() {}
        }
    }

    extension Version.Calendar.Parser: Parsing {

        public typealias Output = Version.Calendar

        public typealias Failure = Version.Calendar.Error

        public typealias Body = Never

        public func parse(_ input: inout Input) throws(Version.Calendar.Error) -> Version.Calendar {
            let origin = input.checkpoint
            var offset = Offset()

            let yearValue = try Self.parseNumber(&input, offset: &offset, from: origin)
            guard let rawYear = Swift::Int(exactly: yearValue) else {
                throw .invalidCalendarIdentifier(
                    input: Self.calendarString(in: &input, from: origin),
                    identifier: Swift::String(yearValue),
                    range: Version.range(between: 0, and: offset.value)
                )
            }
            let year = Calendar::Calendar.Gregorian.Year(rawValue: rawYear)

            var month: Calendar::Calendar.Gregorian.Month?
            var micro: Swift::UInt?

            if Self.consume(0x2E, from: &input) {
                offset.advance()
                let monthStart = offset.value
                let monthValue = try Self.parseNumber(&input, offset: &offset, from: origin)
                guard let rawMonth = Swift::Int(exactly: monthValue) else {
                    throw .invalidCalendarIdentifier(
                        input: Self.calendarString(in: &input, from: origin),
                        identifier: Swift::String(monthValue),
                        range: Version.range(between: monthStart, and: offset.value)
                    )
                }
                do throws(Calendar::Calendar.Gregorian.Month.Error) {
                    month = try Calendar::Calendar.Gregorian.Month(rawMonth)
                } catch {
                    throw .invalidMonth(
                        input: Self.calendarString(in: &input, from: origin),
                        value: rawMonth,
                        range: Version.range(between: monthStart, and: offset.value)
                    )
                }
                if Self.consume(0x2E, from: &input) {
                    offset.advance()
                    micro = try Self.parseNumber(&input, offset: &offset, from: origin)
                }
            }

            var modifier: Swift::String?
            if Self.consume(0x2D, from: &input) {
                offset.advance()
                modifier = try Self.parseModifier(&input, from: origin, at: offset)
            }

            switch (month, micro) {
            case (nil, _):
                return .yearOnly(year: year, modifier: modifier)

            case (let month?, nil):
                return .yearMonth(year: year, month: month, modifier: modifier)

            case (let month?, let micro?):
                return .full(year: year, month: month, micro: .init(micro), modifier: modifier)
            }
        }

        static func calendarString(in input: inout Input, from origin: Input.Checkpoint) -> Swift::String {
            let here = input.checkpoint
            input.seek(to: origin)
            let bytes = Self.scan(&input) { Version.Calendar.isCalendarByte($0) }
            input.seek(to: here)
            return Self.string(bytes)
        }

        static func scan(_ input: inout Input, while predicate: (Byte) -> Swift::Bool) -> [Byte] {
            let start = input.checkpoint
            var count = 0
            while let byte = input.next(), predicate(byte) {
                count += 1
            }
            input.seek(to: start)
            var bytes: [Byte] = []
            bytes.reserveCapacity(count)
            while bytes.count < count, let byte = input.next() {
                bytes.append(byte)
            }
            return bytes
        }

        static func consume(_ code: Swift::UInt8, from input: inout Input) -> Swift::Bool {
            let mark = input.checkpoint
            if let byte = input.next(), byte.bitPattern == code {
                return true
            }
            input.seek(to: mark)
            return false
        }

        static func string(_ bytes: [Byte]) -> Swift::String {
            Swift::String(decoding: bytes, as: Swift::UTF8.self)
        }

        static func take(
            _ input: inout Input,
            offset: inout Offset,
            where predicate: (Byte) -> Swift::Bool
        ) -> Byte? {
            let mark = input.checkpoint
            if let byte = input.next(), predicate(byte) {
                offset.advance()
                return byte
            }
            input.seek(to: mark)
            return nil
        }

        static func parseNumber(
            _ input: inout Input,
            offset: inout Offset,
            from origin: Input.Checkpoint
        ) throws(Version.Calendar.Error) -> Swift::UInt {
            let start = offset.value
            let mark = input.checkpoint
            var value: Swift::UInt = 0
            var overflows = false
            while let byte = Self.take(&input, offset: &offset, where: { ASCII.Classification.isDigit($0.bitPattern) }) {
                let (scaled, scaling) = value.multipliedReportingOverflow(by: 10)
                let (next, adding) = scaled.addingReportingOverflow(Swift::UInt(byte.bitPattern &- 0x30))
                overflows = overflows || scaling || adding
                value = next
            }
            guard offset.value != start, !overflows else {
                input.seek(to: mark)
                let digits = Self.scan(&input) { ASCII.Classification.isDigit($0.bitPattern) }
                throw .invalidCalendarIdentifier(
                    input: Self.calendarString(in: &input, from: origin),
                    identifier: Self.string(digits),
                    range: Version.range(between: start, and: offset.value)
                )
            }
            return value
        }

        static func parseModifier(
            _ input: inout Input,
            from origin: Input.Checkpoint,
            at offset: Offset
        ) throws(Version.Calendar.Error) -> Swift::String {
            let bytes = Self.scan(&input) { Version.Calendar.isModifierByte($0) }
            guard !bytes.isEmpty else {
                throw .emptyModifier(
                    input: Self.calendarString(in: &input, from: origin),
                    range: Version.range(between: offset.value, and: offset.value)
                )
            }
            return Self.string(bytes)
        }
    }

    extension Version.Calendar {
        static func isCalendarByte(_ byte: Byte) -> Swift::Bool {
            ASCII.Classification.isAlphanumeric(byte.bitPattern) || byte.bitPattern == 0x2E
                || byte.bitPattern == 0x2D
        }

        static func isModifierByte(_ byte: Byte) -> Swift::Bool {
            ASCII.Classification.isAlphanumeric(byte.bitPattern) || byte.bitPattern == 0x2D
        }
    }

    extension Version.Calendar.Parser: Swift.Equatable where Input: Swift.Equatable {}
    extension Version.Calendar.Parser: Swift.Hashable where Input: Swift.Hashable {}
#endif
