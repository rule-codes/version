import Testing
import Version

@Suite struct `Version.Opaque Tests` {
    @Test
    func `Keeps the text as written`() {
        let version = Version.Opaque("9fceb02d0ae598e95dc970b74767f19372d61af8")
        #expect(version.value == "9fceb02d0ae598e95dc970b74767f19372d61af8")
        #expect(version.description == "9fceb02d0ae598e95dc970b74767f19372d61af8")
    }

    @Test
    func `Equal text is equal`() {
        #expect(Version.Opaque("v2") == Version.Opaque("v2"))
        #expect(Version.Opaque("v2") != Version.Opaque("v3"))
    }
}
