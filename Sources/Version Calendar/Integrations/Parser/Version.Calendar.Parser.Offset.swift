#if Parser && Calendar
    import Version

    extension Version.Calendar.Parser {

        struct Offset {

            private(set) var value: Swift::UInt = 0
        }
    }

    extension Version.Calendar.Parser.Offset {

        mutating func advance() {
            self.value += 1
        }
    }
#endif
