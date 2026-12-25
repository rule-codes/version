import Foundation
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

    @Test
    func `Codes as its text`() throws {
        let data = try JSONEncoder().encode(Version.Opaque("v2"))
        #expect(String(decoding: data, as: UTF8.self) == "\"v2\"")
        #expect(try JSONDecoder().decode(Version.Opaque.self, from: data) == Version.Opaque("v2"))
    }

    @Test
    func `A string literal is its text`() {
        let version: Version.Opaque = "6.4-dev"
        #expect(version == Version.Opaque("6.4-dev"))
    }
}
