#if Serializer && Calendar
    public import Byte
    public import Serializer
    public import Version

    extension Version.Calendar {
        @frozen public struct Serializer<Buffer: Swift::RangeReplaceableCollection>
        where Buffer: Swift::Sendable, Buffer.Element == Byte {
            @inlinable
            public init() {}
        }
    }

    extension Version.Calendar.Serializer: Serializing {

        public typealias Output = Version.Calendar
        public typealias Failure = Swift::Never

        public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) {
            buffer.append(contentsOf: output.description.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }

    extension Version.Calendar.Serializer: Swift.Equatable where Buffer: Swift.Equatable {}
    extension Version.Calendar.Serializer: Swift.Hashable where Buffer: Swift.Hashable {}
#endif
