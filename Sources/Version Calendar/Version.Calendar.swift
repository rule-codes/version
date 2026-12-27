#if Calendar
    public import Tagged
    public import Calendar_Gregorian
    public import Version

    extension Version {

        @frozen public enum Calendar: Swift::Hashable, Swift::Comparable, Swift::CustomStringConvertible {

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
            var text = ""
            text.reserveCapacity(96 &+ (self.normalized().modifier?.utf8.count ?? 0))
            switch self {
            case .yearOnly(let year, let modifier):
                text += ".yearOnly(year: "
                text += Swift::String(Swift::Int(year))
                Self.append(modifier, to: &text)

            case .yearMonth(let year, let month, let modifier):
                text += ".yearMonth(year: "
                text += Swift::String(Swift::Int(year))
                text += ", month: "
                text += Swift::String(Swift::Int(month))
                Self.append(modifier, to: &text)

            case .full(let year, let month, let micro, let modifier):
                text += ".full(year: "
                text += Swift::String(Swift::Int(year))
                text += ", month: "
                text += Swift::String(Swift::Int(month))
                text += ", micro: "
                text += Swift::String(micro.underlying)
                Self.append(modifier, to: &text)
            }
            return text
        }

        static func append(_ modifier: Swift::String?, to text: inout Swift::String) {
            text += ", modifier: "
            text += modifier?.debugDescription ?? "nil"
            text += ")"
        }
    }
#endif

#if Parser && Calendar

    internal import Parser
    internal import Text

    extension Version.Calendar {

        public init(parsing calverString: Swift::String) throws(Version.Calendar.Error) {
            for (offset, byte) in calverString.utf8.enumerated() where byte >= 0x80 {
                throw .nonASCIICharacters(
                    input: calverString,
                    range: Version.range(between: Swift::UInt(offset), and: Swift::UInt(offset) + 1)
                )
            }
            let bytes = [Byte](utf8: calverString)
            var input = Swift::ArraySlice(bytes)
            self = try Version.Calendar.Parser().parse(&input)
            if !input.isEmpty {
                throw .invalidCalendarIdentifier(
                    input: calverString,
                    identifier: Swift::String(decoding: input.map(\.bitPattern), as: Swift::UTF8.self),
                    range: Version.range(
                        between: Swift::UInt(bytes.dropLast(input.count).count),
                        and: Swift::UInt(bytes.count)
                    )
                )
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
