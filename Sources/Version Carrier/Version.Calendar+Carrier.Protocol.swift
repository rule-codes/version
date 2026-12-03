#if Carrier && Calendar
    public import Carrier
    public import Version

    extension Version.Calendar: Carrier.`Protocol` {

        public typealias Underlying = Version.Calendar
    }
#endif
