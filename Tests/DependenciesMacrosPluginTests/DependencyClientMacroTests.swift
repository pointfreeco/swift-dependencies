import DependenciesMacrosPlugin
import MacroTesting
import SnapshotTesting
import XCTest

final class DependencyClientMacroTests: BaseTestCase {
  override func invokeTest() {
    withMacroTesting(
      record: .failed,
      macros: [DependencyClientMacro.self]
    ) {
      super.invokeTest()
    }
  }

  func testBasics() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config: Bool = false
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        var config: Bool = false
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          config: Bool = false,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Bool = false
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testEndpointsBeforeNonEndpoints() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var endpoint1: () -> Void
        var endpoint2: () -> Void
        var identifier: String
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var endpoint1: () -> Void
        @DependencyEndpoint
        var endpoint2: () -> Void
        var identifier: String

        init(
          endpoint1: @escaping () -> Void,
          endpoint2: @escaping () -> Void,
          identifier: String
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint1 = endpoint1
          self._endpoint2 = endpoint2
          self.identifier = identifier
        }

        init(
          identifier: String
        ) {
          self.identifier = identifier
        }
      }
      """
    }
  }

  func testEndpointMacroAlreadyApplied() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        @DependencyEndpoint var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint var endpoint: () -> Void

        init(
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testLetBinding() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var endpoint: () -> Void
        let config: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var endpoint: () -> Void
        let config: () -> Void

        init(
          endpoint: @escaping () -> Void,
          config: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
          self.config = config
        }

        init(
          config: @escaping () -> Void
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testBooleanLiteral() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config = false
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        var config = false
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          config: Swift.Bool = false,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Swift.Bool = false
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testFloatLiteral() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config = 1.0
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        var config = 1.0
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          config: Swift.Double = 1.0,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Swift.Double = 1.0
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testIntegerLiteral() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config = 1
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        var config = 1
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          config: Swift.Int = 1,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Swift.Int = 1
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testStringLiteral() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config = "Blob"
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        var config = "Blob"
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          config: Swift.String = "Blob",
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Swift.String = "Blob"
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testPrivate_WithoutDefault() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        private var config: Bool
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        private var config: Bool
        @DependencyEndpoint
        var endpoint: () -> Void

        private init(
          config: Bool,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        private init(
          config: Bool
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testStaticVar() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config: () -> Void
        static var value = Client()
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var config: () -> Void
        static var value = Client()

        init(
          config: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._config = config
        }

        init() {
        }
      }
      """
    }
  }

  func testDefaultValue() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var endpoint: () -> Int = { 42 }
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var endpoint: () -> Int = { 42 }

        init(
          endpoint: @escaping () -> Int
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testPrivate_WithDefault() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        private var config: Bool = false
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      struct Client {
        private var config: Bool = false
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testPublic_PublicProperties() {
    assertMacro {
      """
      @DependencyClient
      public struct Client {
        private var config: Bool = false
        public var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      public struct Client {
        private var config: Bool = false
        @DependencyEndpoint
        public var endpoint: () -> Void

        public init(
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        public init() {
        }
      }
      """
    }
  }

  func testPublic_InternalProperties() {
    assertMacro {
      """
      @DependencyClient
      public struct Client {
        private var config: Bool = false
        var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      public struct Client {
        private var config: Bool = false
        @DependencyEndpoint
        var endpoint: () -> Void

        init(
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testPackage() {
    assertMacro {
      """
      @DependencyClient
      package struct Client {
        package var endpoint: () -> Void
      }
      """
    } expansion: {
      """
      package struct Client {
        @DependencyEndpoint
        package var endpoint: () -> Void

        package init(
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        package init() {
        }
      }
      """
    }
  }

  func testSendable() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Void
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testOptional() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var name: String?
        var endpoint: @Sendable () -> Void
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        var name: String?
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        init(
          name: String? = nil,
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.name = name
          self._endpoint = endpoint
        }

        init(
          name: String? = nil
        ) {
          self.name = name
        }
      }
      """
    }
  }

  func testComputedProperty() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Void

        var name: String {
          "Blob"
        }
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        var name: String {
          "Blob"
        }

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testComputedPropertyGet() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Void

        var name: String {
          get {
            "Blob"
          }
        }
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        var name: String {
          get {
            "Blob"
          }
        }

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testComputedPropertyWillSet() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () throws -> Void {
          willSet {
            print("!")
          }
        }
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        @DependencyEndpoint
        var endpoint: @Sendable () throws -> Void {
          willSet {
            print("!")
          }
        }

        init(
          endpoint: @Sendable @escaping () throws -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testWithDependencyEndpointIgnored() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
      
        let id = UUID()
        var endpoint: @Sendable () -> Void

        @DependencyEndpointIgnored
        var ignoredVar: @Sendable () -> Void
      }
      """
    } expansion: {
      """
      struct Client: Sendable {

        let id = UUID()
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        @DependencyEndpointIgnored
        var ignoredVar: @Sendable () -> Void

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testWithDependencyMacro() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        @Dependency(TypedDependency.self) var typedDependency
        @Dependency(TypedDependency.self) var typedDependency: TypedDependency
        @Dependency(\\.dependency1) var dependency1
        @Dependency(\\.dependency2) var dependency2: DependencyTwo

        let id = UUID()
        var endpoint: @Sendable () -> Void
      }
      """
    } expansion: {
      #"""
      struct Client: Sendable {
        @Dependency(TypedDependency.self) var typedDependency
        @Dependency(TypedDependency.self) var typedDependency: TypedDependency
        @Dependency(\.dependency1) var dependency1
        @Dependency(\.dependency2) var dependency2: DependencyTwo

        let id = UUID()
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """#
    }
  }

  func testLet_WithDefault() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        let id = UUID()
        var endpoint: @Sendable () -> Void
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        let id = UUID()
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        init(
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testLet_WithoutDefault() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        let id: UUID
        var endpoint: @Sendable () -> Void
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        let id: UUID
        @DependencyEndpoint
        var endpoint: @Sendable () -> Void

        init(
          id: UUID,
          endpoint: @Sendable @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.id = id
          self._endpoint = endpoint
        }

        init(
          id: UUID
        ) {
          self.id = id
        }
      }
      """
    }
  }

  func testUninitializedEndpointDiagnostic() {
    assertMacro {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Int
      }
      """
    } diagnostics: {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Int
            ┬────────────────────────────
            ╰─ 🛑 Default value required for non-throwing closure 'endpoint'

      Defaults are required so that the macro can generate a default, "unimplemented" version of the dependency via 'Client()'. The default value can be anything and does not need to signify a real value. For example, if the endpoint returns a boolean, you can return 'false', or if it returns an array, you can return '[]'.

      See the documentation for @DependencyClient for more information: https://swiftpackageindex.com/pointfreeco/swift-dependencies/main/documentation/dependenciesmacros/dependencyclient()#Restrictions
               ✏️ Insert '= { <#Int#> }'
      }
      """
    }fixes: {
      """
      @DependencyClient
      struct Client: Sendable {
        var endpoint: @Sendable () -> Int = { <#Int#> }
      }
      """
    } expansion: {
      """
      struct Client: Sendable {
        @DependencyEndpoint
        var endpoint: @Sendable () -> Int = { <#Int#> }

        init(
          endpoint: @Sendable @escaping () -> Int
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
        }

        init() {
        }
      }
      """
    }
  }

  func testAvailability() {
    assertMacro([DependencyClientMacro.self, DependencyEndpointMacro.self]) {
      """
      @DependencyClient
      struct Client {
        var fetch: (_ id: Int) throws -> String
      }
      """
    } expansion: {
      #"""
      struct Client {
        @available(iOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(macOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(tvOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(watchOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.")
        var fetch: (_ id: Int) throws -> String {
          get {
            _fetch
          }
          set {
            _fetch = newValue
          }
        }

        func fetch(id p0: Int) throws -> String {
          try self.fetch(p0)
        }

        @available(iOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(macOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(tvOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(watchOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") private var _fetch: (_ id: Int) throws -> String = { _ in
          DependenciesMacros._reportIssue("Unimplemented: '\(Self.self).fetch'")
          throw DependenciesMacros.Unimplemented("fetch")
        }

        init(
          fetch: @escaping (_ id: Int) throws -> String
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._fetch = fetch
        }

        init() {
        }
      }
      """#
    }
  }

  func testAvailability_WithDependencyEndpoint() {
    assertMacro([DependencyClientMacro.self, DependencyEndpointMacro.self]) {
      """
      @DependencyClient
      struct Client {
        @DependencyEndpoint(method: "foo")
        var fetch: (_ id: Int) throws -> String
      }
      """
    } expansion: {
      #"""
      struct Client {
        @available(iOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(macOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(tvOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(watchOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.")
        var fetch: (_ id: Int) throws -> String {
          get {
            _fetch
          }
          set {
            _fetch = newValue
          }
        }

        func foo(id p0: Int) throws -> String {
          try self.fetch(p0)
        }

        @available(iOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(macOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(tvOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(watchOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") private var _fetch: (_ id: Int) throws -> String = { _ in
          DependenciesMacros._reportIssue("Unimplemented: '\(Self.self).fetch'")
          throw DependenciesMacros.Unimplemented("fetch")
        }

        init(
          fetch: @escaping (_ id: Int) throws -> String
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._fetch = fetch
        }

        init() {
        }
      }
      """#
    }
  }

  func testAvailability_NoMethod() {
    assertMacro([DependencyClientMacro.self, DependencyEndpointMacro.self]) {
      """
      @DependencyClient
      struct Client {
        var fetch: (Int) throws -> String
      }
      """
    } expansion: {
      #"""
      struct Client {
        var fetch: (Int) throws -> String {
          get {
            _fetch
          }
          set {
            _fetch = newValue
          }
        }

        private var _fetch: (Int) throws -> String = { _ in
          DependenciesMacros._reportIssue("Unimplemented: '\(Self.self).fetch'")
          throw DependenciesMacros.Unimplemented("fetch")
        }

        init(
          fetch: @escaping (Int) throws -> String
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._fetch = fetch
        }

        init() {
        }
      }
      """#
    }
  }

  func testMissingTypeAnnotation() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var endpoint: () -> Void
        var value = Value()
      }
      """
    } diagnostics: {
      """
      @DependencyClient
      struct Client {
        var endpoint: () -> Void
        var value = Value()
            ┬──────────────
            ╰─ 🛑 '@DependencyClient' requires 'value' to have a type annotation in order to generate a memberwise initializer
               ✏️ Insert ': <#Type#>'
      }
      """
    } fixes: {
      """
      @DependencyClient
      struct Client {
        var endpoint: () -> Void
        var value: <#Type#> = Value()
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var endpoint: () -> Void
        var value: <#Type#> = Value()

        init(
          endpoint: @escaping () -> Void,
          value: <#Type#> = Value()
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._endpoint = endpoint
          self.value = value
        }

        init(
          value: <#Type#> = Value()
        ) {
          self.value = value
        }
      }
      """
    }
  }

  func testNonClosureDefault() {
    assertMacro {
      """
      @DependencyClient
      struct Foo {
        var bar: () -> Int = unimplemented()
      }
      """
    } diagnostics: {
      """
      @DependencyClient
      struct Foo {
        var bar: () -> Int = unimplemented()
                             ┬──────────────
                             ├─ 🛑 '@DependencyClient' default must be closure literal
                             ╰─ ⚠️ Do not use 'unimplemented' with '@DependencyClient'; the '@DependencyClient' macro already includes the behavior of 'unimplemented'.
      }
      """
    }
  }

  func testFatalError() {
    assertMacro {
      """
      @DependencyClient
      struct Blah {
        public var foo: () -> String = { fatalError() }
        public var bar: () -> String = { fatalError("Goodbye") }
      }
      """
    } diagnostics: {
      """
      @DependencyClient
      struct Blah {
        public var foo: () -> String = { fatalError() }
                                         ┬───────────
                                         ╰─ ⚠️ Prefer returning a default mock value over 'fatalError()' to avoid crashes in previews and tests.

      The default value can be anything and does not need to signify a real value. For example, if the endpoint returns a boolean, you can return 'false', or if it returns an array, you can return '[]'.
                                            ✏️ Wrap in a synchronously executed closure to silence this warning
        public var bar: () -> String = { fatalError("Goodbye") }
                                         ┬────────────────────
                                         ╰─ ⚠️ Prefer returning a default mock value over 'fatalError()' to avoid crashes in previews and tests.

      The default value can be anything and does not need to signify a real value. For example, if the endpoint returns a boolean, you can return 'false', or if it returns an array, you can return '[]'.
                                            ✏️ Wrap in a synchronously executed closure to silence this warning
      }
      """
    } fixes: {
      """
      @DependencyClient
      struct Blah {
        public var foo: () -> String = { { fatalError() }() }
        public var bar: () -> String = { { fatalError("Goodbye") }() }
      }
      """
    } expansion: {
      """
      struct Blah {
        @DependencyEndpoint
        public var foo: () -> String = { { fatalError() }() }
        @DependencyEndpoint
        public var bar: () -> String = { { fatalError("Goodbye") }() }

        public init(
          foo: @escaping () -> String,
          bar: @escaping () -> String
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._foo = foo
          self._bar = bar
        }

        public init() {
        }
      }
      """
    }
  }

  func testComments() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var config: Bool = false  // This is a comment
        var endpoint: () -> Void  // And this is a comment
      }
      """
    } expansion: {
      """
      struct Client {
        var config: Bool = false  // This is a comment
        @DependencyEndpoint
        var endpoint: () -> Void  // And this is a comment

        init(
          config: Bool = false,
          endpoint: @escaping () -> Void
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self.config = config
          self._endpoint = endpoint
        }

        init(
          config: Bool = false
        ) {
          self.config = config
        }
      }
      """
    }
  }

  func testEscapedIdentifier() {
    assertMacro {
      """
      @DependencyClient
      struct Client {
        var `return`: () throws -> Int
        var `switch`: (_ value: Int) -> Void
        var `default`: Int = 0
      }
      """
    } expansion: {
      """
      struct Client {
        @DependencyEndpoint
        var `return`: () throws -> Int
        @DependencyEndpoint @available(iOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(macOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(tvOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.") @available(watchOS, deprecated: 9999, message: "This property has a method equivalent that is preferred for autocomplete via this deprecation. It is perfectly fine to use for overriding and accessing via '@Dependency'.")
        var `switch`: (_ value: Int) -> Void
        var `default`: Int = 0

        init(
          `return`: @escaping () throws -> Int,
          `switch`: @escaping (_ value: Int) -> Void,
          `default`: Int = 0
        ) {
          #if DEBUG
          func __dependencyClientIsolationProbe() {
          }
          #sourceLocation(file: "Test.swift", line: 1)
          #IsolationCheck(client: __dependencyClientIsolationProbe)
          #sourceLocation()
          #endif
          self._return = `return`
          self._switch = `switch`
          self.`default` = `default`
        }

        init(
          `default`: Int = 0
        ) {
          self.`default` = `default`
        }
      }
      """
    }
  }
}
