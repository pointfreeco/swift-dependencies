#if canImport(ObjectiveC)
  import DependenciesMacros
  import IssueReporting
  import XCTest

  final class DependencyClientTests: BaseTestCase {
    func testUnimplementedEndpoint() throws {
      let client = Client()

      XCTExpectFailure {
        $0.compactDescription == """
          failed - Unimplemented: 'Client.fetch'
          """
      }

      do {
        let _ = try client.fetch()
        XCTFail("Client.fetch should throw an error.")
      } catch is DependenciesMacros.Unimplemented {
      } catch {
        XCTFail("Expected DependenciesMacros.Unimplemented, got \(error).")
      }
    }

    func testUnimplementedWithNonThrowingEndpoint() {
      let client = ClientWithNonThrowingEndpoint()

      XCTExpectFailure {
        XCTAssertEqual(client.fetch(), 42)
      } issueMatcher: {
        $0.compactDescription == """
          failed - Unimplemented: \'ClientWithNonThrowingEndpoint.fetch\'
          """
      }

      XCTExpectFailure {
        XCTAssertEqual(client.fetchWithUnimplemented(), 42)
      } issueMatcher: {
        $0.compactDescription == """
          failed - Unimplemented: \'ClientWithNonThrowingEndpoint.fetchWithUnimplemented\'
          """
          || $0.compactDescription == """
            failed - Unimplemented …

              Defined in 'ClientWithNonThrowingEndpoint' at:
                DependenciesMacrosPluginTests/DependencyClientTests.swift:\(ClientWithNonThrowingEndpoint.line + 1)
            """
      }
    }

    func testUnimplementedWithTypedThrowingEndpoint() {
      let client = ClientWithTypedThrowingEndpoints()

      XCTExpectFailure {
        $0.compactDescription == """
          failed - Unimplemented: 'ClientWithTypedThrowingEndpoints.fetch'
          """
      }

      do throws(ClientWithTypedThrowingEndpoints.Error) {
        _ = try client.fetch(id: 42)
        XCTFail("ClientWithTypedThrowingEndpoints.fetch should throw an error.")
      } catch {
        XCTAssertEqual(error, .notFound)
      }
    }

    func testUnimplementedWithTypedThrowingOptionalEndpoint() async throws {
      let client = ClientWithTypedThrowingEndpoints()
      XCTExpectFailure {
        $0.compactDescription == "failed - Unimplemented: 'ClientWithTypedThrowingEndpoints.name'"
      }
      let name = try await client.name()
      XCTAssertNil(name)
    }

    func testUnimplementedWithNeverThrowingEndpoint() {
      let client = ClientWithTypedThrowingEndpoints()
      XCTExpectFailure {
        $0.compactDescription == "failed - Unimplemented: 'ClientWithTypedThrowingEndpoints.reset'"
      }
      client.reset()
    }

    func testUnimplementedWithTypedThrowingVoidEndpoint() throws {
      let client = ClientWithTypedThrowingEndpoints()

      XCTExpectFailure {
        $0.compactDescription == """
          failed - Unimplemented: 'ClientWithTypedThrowingEndpoints.signOut'
          """
      }

      try client.signOut()
    }
  }

  @DependencyClient
  struct Client {
    var fetch: () throws -> Int
  }

  @DependencyClient
  struct ClientWithNonThrowingEndpoint {
    var fetch: () -> Int = { 42 }
    static let line = #line
    var fetchWithUnimplemented: () -> Int = { unimplemented(placeholder: 42) }
  }

  @DependencyClient
  struct ClientWithTypedThrowingEndpoints {
    enum Error: Swift.Error { case notFound }
    var fetch: (_ id: Int) throws(Error) -> Int = { _ in throw .notFound }
    var signOut: () throws(Error) -> Void
    var name: () async throws(Error) -> String?
    var reset: () throws(Never) -> Void
  }
#endif
