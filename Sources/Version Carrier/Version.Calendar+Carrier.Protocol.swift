#if Carrier && Calendar
    public import Carrier
    public import Version_Calendar

    extension Version.Calendar: Carrier.`Protocol` {

        public typealias Underlying = Version.Calendar
    }
#endif
