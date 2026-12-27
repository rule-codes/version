#if Parser
    internal import Byte
    internal import Ordinal
    package import Text

    extension Version {

        struct Scanner {

            let text: ArraySlice<Byte>

            var rest: ArraySlice<Byte>

            init(_ text: ArraySlice<Byte>) {
                self.text = text
                self.rest = text
            }
        }
    }

    extension Version.Scanner {

        mutating func take(_ code: Swift::UInt8) -> Swift::Bool {
            guard self.rest.first?.bitPattern == code else { return false }
            self.rest = self.rest.dropFirst()
            return true
        }

        mutating func take(_ run: ArraySlice<Byte>) {
            self.rest = self.rest.dropFirst(run.count)
        }

        func range(of run: ArraySlice<Byte>) -> Text.Range {
            Version.range(
                between: self.offset(before: self.rest),
                and: self.offset(before: self.rest.dropFirst(run.count))
            )
        }

        private func offset(before rest: ArraySlice<Byte>) -> Swift::UInt {
            Swift::UInt(self.text.dropLast(rest.count).count)
        }
    }

    extension Version.Scanner {

        static func string(_ run: ArraySlice<Byte>) -> Swift::String {
            Swift::String(decoding: run.lazy.map(\.bitPattern), as: Swift::UTF8.self)
        }

        static func value(of digits: ArraySlice<Byte>) -> Swift::UInt? {
            var value: Swift::UInt = 0
            for byte in digits {
                let (scaled, scaling) = value.multipliedReportingOverflow(by: 10)
                let (next, adding) = scaled.addingReportingOverflow(Swift::UInt(byte.bitPattern &- 0x30))
                guard !scaling, !adding else { return nil }
                value = next
            }
            return value
        }

        static func isDigit(_ byte: Byte) -> Swift::Bool {
            (0x30...0x39).contains(byte.bitPattern)
        }
    }

    extension Version {

        package static func range(between one: Swift::UInt, and other: Swift::UInt) -> Text.Range {
            do throws(Text.Range.Error) {
                return try Text.Range(
                    start: Text.Position(_unchecked: Ordinal(Swift::min(one, other))),
                    end: Text.Position(_unchecked: Ordinal(Swift::max(one, other)))
                )
            } catch {
                preconditionFailure()
            }
        }
    }
#endif
