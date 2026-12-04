#if Calendar
    public import Tagged
    public import Calendar_Gregorian

    extension Version {

        public enum Calendar: Swift::Sendable, Swift::Hashable, Swift::Comparable, Swift::CustomStringConvertible {

            case yearOnly(year: Calendar::Calendar.Gregorian.Year, modifier: Swift::String? = nil)

            case yearMonth(year: Calendar::Calendar.Gregorian.Year, month: Calendar::Calendar.Gregorian.Month, modifier: Swift::String? = nil)

            case full(
                year: Calendar::Calendar.Gregorian.Year,
                month: Calendar::Calendar.Gregorian.Month,
                micro: Micro.Value,
                modifier: Swift::String? = nil
            )

        }
    }

    extension Version.Calendar {

        public var description: Swift::String {
            func padded(_ value: Swift::UInt) -> Swift::String {
                value < 10 ? "0\(value)" : Swift::String(value)
            }
            func suffixed(_ value: Swift::String, _ modifier: Swift::String?) -> Swift::String {
                modifier.map { value + "-" + $0 } ?? value
            }
            switch self {
            case .yearOnly(let year, let modifier):
                return suffixed(Swift::String(Swift::Int(year)), modifier)

            case .yearMonth(let year, let month, let modifier):
                return suffixed("\(Swift::Int(year)).\(padded(Swift::UInt(Swift::Int(month))))", modifier)

            case .full(let year, let month, let micro, let modifier):
                return suffixed(
                    "\(Swift::Int(year)).\(padded(Swift::UInt(Swift::Int(month)))).\(padded(micro.underlying))",
                    modifier
                )
            }
        }

        public static func < (lhs: Self, rhs: Self) -> Swift::Bool {
            let (ly, lm, lu, lp, lmod) = lhs.normalized()
            let (ry, rm, ru, rp, rmod) = rhs.normalized()
            if ly != ry { return ly < ry }
            if lm != rm { return lm < rm }
            if lu != ru { return lu < ru }
            if lp != rp { return lp < rp }
            switch (lmod, rmod) {
            case (nil, nil): return false
            case (nil, _?): return false
            case (_?, nil): return true
            case (let l?, let r?): return l < r
            }
        }

        @usableFromInline
        func normalized() -> (
            year: Swift::Int, month: Swift::Int, micro: Swift::UInt, precision: Swift::Int, modifier: Swift::String?
        ) {
            switch self {
            case .yearOnly(let y, let mod):
                return (Swift::Int(y), 0, 0, 0, mod)

            case .yearMonth(let y, let m, let mod):
                return (Swift::Int(y), Swift::Int(m), 0, 1, mod)

            case .full(let y, let m, let micro, let mod):
                return (Swift::Int(y), Swift::Int(m), micro.underlying, 2, mod)
            }
        }

    }
#endif

#if Calendar

    extension Version.Calendar: Swift::CustomDebugStringConvertible {

        public var debugDescription: Swift::String {
            switch self {
            case .yearOnly(let year, let modifier):
                return ".yearOnly(year: " + Self.format(Swift::Int(year))
                    + ", modifier: " + Self.format(modifier) + ")"

            case .yearMonth(let year, let month, let modifier):
                return ".yearMonth(year: " + Self.format(Swift::Int(year))
                    + ", month: " + Self.format(Swift::Int(month))
                    + ", modifier: " + Self.format(modifier) + ")"

            case .full(let year, let month, let micro, let modifier):
                return ".full(year: " + Self.format(Swift::Int(year))
                    + ", month: " + Self.format(Swift::Int(month))
                    + ", micro: " + Swift::String(micro.underlying)
                    + ", modifier: " + Self.format(modifier) + ")"
            }
        }

        @usableFromInline
        static func format(_ value: Swift::Int) -> Swift::String {
            Swift::String(value)
        }

        @usableFromInline
        static func format(_ modifier: Swift::String?) -> Swift::String {
            switch modifier {
            case .none: return "nil"
            case .some(let value): return Swift::String(reflecting: value)
            }
        }
    }
#endif

#if Parser && Calendar

    public import Ordinal
    internal import Parser
    public import Text

    extension Version.Calendar {

        public init(parsing calverString: Swift::String) throws(Version.Calendar.Error) {
            let totalBytes = Swift::UInt(calverString.utf8.count)
            for (offset, byte) in calverString.utf8.enumerated() where byte >= 0x80 {
                throw .nonASCIICharacters(
                    input: calverString,
                    range: Self.range(from: Swift::UInt(offset), to: Swift::UInt(offset) + 1)
                )
            }
            var input = [Byte](utf8: calverString)[...]
            self = try Version.Calendar.Parser().parse(&input)
            if !input.isEmpty {
                let remaining = Swift::UInt(input.count)
                let consumed = totalBytes - remaining
                let trailing = Swift::String(decoding: input.map(\.bitPattern), as: Swift::UTF8.self)
                throw .invalidCalendarIdentifier(
                    input: calverString,
                    identifier: trailing,
                    range: Self.range(from: consumed, to: totalBytes)
                )
            }
        }

        @inlinable
        package static func position(_ offset: Swift::UInt) -> Text.Position {
            Text.Position(_unchecked: Ordinal(offset))
        }

        /// The range from `start` to `end`; callers pass `start <= end`.
        package static func range(from start: Swift::UInt, to end: Swift::UInt) -> Text.Range {
            do throws(Text.Range.Error) {
                return try Text.Range(start: Self.position(start), end: Self.position(end))
            } catch {
                preconditionFailure("error range end precedes its start: \(error)")
            }
        }
    }
#endif

#if Parser && Calendar

    public import Byte
    public import Cursor
    import Parser

    extension Version.Calendar {

        @inlinable
        public static var parser: Version.Calendar.Parser<ArraySlice<Byte>> { Version.Calendar.Parser<ArraySlice<Byte>>() }
    }
#endif
