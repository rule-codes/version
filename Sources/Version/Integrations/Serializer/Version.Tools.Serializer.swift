#if Serializer
    public import Byte
    public import Serializer

    extension Version.Tools {
        @frozen public struct Serializer<Buffer: Swift::RangeReplaceableCollection>
        where Buffer: Swift::Sendable, Buffer.Element == Byte {
            @inlinable
            public init() {}
        }
    }

    extension Version.Tools.Serializer: Serializing {

        public typealias Output = Version.Tools
        public typealias Failure = Swift::Never

        public borrowing func serialize(_ output: borrowing Output, into buffer: inout Buffer) {
            buffer.append(contentsOf: output.description.utf8.lazy.map(Byte.init(bitPattern:)))
        }
    }

    extension Version.Tools.Serializer: Swift.Equatable where Buffer: Swift.Equatable {}
    extension Version.Tools.Serializer: Swift.Hashable where Buffer: Swift.Hashable {}
#endif
