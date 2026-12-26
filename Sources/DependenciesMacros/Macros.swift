/// Improves the ergonomics of dependency clients modeled on structs and closures, as detailed in
/// our ["Designing Dependencies"][designing-dependencies] article.
///
/// To use the macro, simply apply it to the struct interface of your dependency:
///
/// ```swift
/// import DependenciesMacros
///
/// @DependencyClient
/// struct APIClient {
///   var fetchUser: (Int) async throws -> User
///   var saveUser: (User) async throws -> Void
/// }
/// ```
///
/// This adds a number of things to your dependency client types.
///
/// First of all, it provides a default, "unimplemented" value for all of the closure endpoints that
/// do not have one by applying the ``DependencyEndpoint(method:)`` macro. This means you get a very
/// lightweight way to create an instance of this interface:
///
/// ```swift
/// let unimplementedClient = APIClient()
/// ```
///
/// This is a very special implementation of the client. If you invoke any endpoint on this instance
/// it will also cause a test failure when run in tests, and if the endpoint is throwing, it will
/// throw an error. This serves as the perfect client to use as the `testValue` of your
/// dependencies:
///
/// ```swift
/// extension APIClient: TestDependencyKey {
///   static let testValue = APIClient()
/// }
/// ```
///
/// This makes it so that while testing your feature, if an execution flow ever uses an endpoint
/// that you did not explicitly override in the test, a failure will be triggered. Manually
/// maintaining an unimplemented client can be laborious, but now the macro provides one to you for
/// free.
///
/// Second, the macro will generate methods with named arguments for any of your closure endpoints
/// that have tuple argument labels. This is done by applying the ``DependencyEndpoint(method:)``
/// macro to each closure property, so read the documentation for that macro for more
/// detailed information.
///
/// As an example, if you change the above `APIClient` like so:
///
/// ```diff
///  @DependencyClient
///  struct APIClient {
/// -  var fetchUser: (Int) async throws -> User
/// +  var fetchUser: (_ id: Int) async throws -> User
///    var saveUser: (User) async throws -> Void
///  }
/// ```
///
/// …then a method `fetchUser(id:)` is automatically added to the client:
///
/// ```swift
/// let client = APIClient()
///
/// let user = try await client.fetchUser(id: 42)
/// ```
///
/// This fixes one of the biggest problems of dealing with struct interfaces for dependencies, and
/// that is the loss of argument labels.
///
/// And finally, it generates a public initializer for all of the endpoints automatically:
///
/// ```swift
/// let liveClient = APIClient(
///   fetchUser: { id in … },
///   saveUser: { user in … }
/// )
/// ```
///
/// This is particularly useful when modularizing your dependencies (as explained
/// [here][separating-interface-implementation]) as you will need a public initializer to create
/// instances of the client. Creating that initializer manually is quite laborious, and you have to
/// update it each time a new endpoint is added to the client.
///
/// ## Restrictions
///
/// Usage of the ``DependencyClient()`` macro does have a restriction to be aware of. If your
/// client has a non-throwing endpoint or one with a specific error type, you must supply a
/// default unless it returns `Void` or an optional. The macro treats `throws(Error)` as a
/// specific error type because `Error` may be nested in the client. Use plain `throws` for
/// an endpoint that can throw any error.
///
/// ```swift
/// @DependencyClient
/// struct APIClient {
///   // 🛑 Default value required for closure 'isFavorite'
///   var isFavorite: () -> Bool
/// }
/// ```
///
/// The error also comes with a helpful fix-it to let you know what needs to be done:
///
/// ```swift
/// @DependencyClient
/// struct APIClient {
///   var isFavorite: () -> Bool = { <#Bool#> }
/// }
/// ```
///
/// The reason we require a default for these endpoints is so that you immediately get access to
/// a default client via `APIClient()`, which is handy to use in tests and SwiftUI previews. The
/// only way to do this, without crashing at runtime, is if you provide defaults for your endpoints.
///
/// To fix you must supply a closure that returns a default value. The default value can be anything
/// and does not need to signify a real value. For example, if the endpoint returns a boolean, you
/// can return `false`, or if it returns an array, you can return `[]`.`
///
/// [designing-dependencies]: https://swiftpackageindex.com/pointfreeco/swift-dependencies/main/documentation/dependencies/designingdependencies
/// [separating-interface-implementation]: https://swiftpackageindex.com/pointfreeco/swift-dependencies/main/documentation/dependencies/livepreviewtest#Separating-interface-and-implementation
@attached(member, names: named(init))
@attached(memberAttribute)
public macro DependencyClient() =
  #externalMacro(
    module: "DependenciesMacrosPlugin", type: "DependencyClientMacro"
  )

/// Provides a default, "unimplemented" value to a closure property.
///
/// This macro is automatically applied to all closure properties of a struct annotated with
/// ``DependencyClient``.
///
/// If an "unimplemented" closure is invoked and not overridden, a test failure will be emitted, and
/// the endpoint will throw an error if it uses untyped `throws`. An endpoint with a specific
/// error type uses its supplied default, or returns `()` or `nil` when possible.
///
/// If the closure this macro is applied to provides argument labels for the input tuple, then a
/// corresponding method will also be generated with named labels. For example, this:
///
/// ```swift
/// @DependencyEndpoint
/// var fetchUser: (_ id: User.ID) async throws -> User
/// ```
///
/// …expands to this:
///
/// ```swift
/// var fetchUser: (_ id: User.ID) async throws -> User
/// func fetchUser(id: User.ID) async throws -> User {
///   try await self.fetchUser(id)
/// }
/// ```
///
/// Now you can use a clearer syntax at the call site of invoking this endpoint:
///
/// ```swift
/// let client = APIClient()
/// let user = try await client.fetchUser(id: 42)
/// ```
///
/// You can also modify the name of the generated method, which can be handy for creating overloaded
/// method names:
///
/// ```swift
/// @DependencyEndpoint(method: "fetchUser")
/// var fetchUserByID: (_ id: User.ID) async throws -> User
/// @DependencyEndpoint(method: "fetchUser")
/// var fetchUserBySubscriptionID: (_ subscriptionID: Subscription.ID) async throws -> User
/// ```
///
/// This expands to:
///
/// ```swift
/// var fetchUserByID: (_ id: User.ID) async throws -> User
/// func fetchUser(id: User.ID) async throws -> User {
///   self.fetchUserByID(id)
/// }
/// var fetchUserBySubscriptionID: (_ subscriptionID: Subscription.ID) async throws -> User
/// func fetchUser(subscriptionID: Subscription.ID) async throws -> User {
///   self.fetchUserBySubscriptionID(subscriptionID)
/// }
/// ```
///
/// Now you can have an overloaded version of `fetchUser` that takes different arguments:
///
/// ```swift
/// let client = APIClient()
/// let user1 = try await client.fetchUser(id: 42)
/// let user2 = try await client.fetchUser(subscriptionID: "sub_deadbeef")
/// ```
@attached(accessor, names: named(init), named(get), named(set))
@attached(peer, names: arbitrary)
public macro DependencyEndpoint(method: String = "") =
  #externalMacro(
    module: "DependenciesMacrosPlugin", type: "DependencyEndpointMacro"
  )

@attached(accessor, names: named(willSet))
public macro DependencyEndpointIgnored() =
  #externalMacro(module: "DependenciesMacrosPlugin", type: "DependencyEndpointIgnoredMacro")

/// Creates a dependency values entry.
///
/// Use this macro to register a custom dependency on ``DependencyValues`` without having to declare
/// a separate ``TestDependencyKey`` or ``DependencyKey`` conformance:
///
/// ```swift
/// extension DependencyValues {
///   @DependencyEntry var apiClient: any APIClient = MockAPIClient()
/// }
/// ```
///
/// The macro will synthesize a dependency key type behind the scenes and generate the property's
/// `get`/`set` accessors with the following rules:
///
///   * The value provided to the `@DependencyEntry` is used as the ``TestDependencyKey/testValue``
///     in the ``TestDependencyKey`` conformance.
///   * If the `liveValue` argument is provided to `@DependencyEntry`, then the synthesized key
///     type will conform to ``DependencyKey`` and provide the specified
///     ``DependencyKey/liveValue``:
///
///     ```swift
///     extension DependencyValues {
///       @DependencyEntry(liveValue: LiveAPIClient())
///       var apiClient: any APIClient = MockAPIClient()
///     }
///     ```
///   * If a string is supplied as the first argument, then the synthesized key type is made public
///     and uses that exact name:
///
///     ```swift
///     extension DependencyValues {
///       @DependencyEntry("APIClientKey")
///       public var apiClient: any APIClient = MockAPIClient()
///     }
///     ```
///   * If no explicit key name is supplied and the dependency entry itself is `public`, then the
///     synthesized key type is made public and named after the property with `Key` appended. For
///     example, `apiClient` becomes `ApiClientKey`.
///
/// If you want to separate the live implementation from the interface of your dependency, you will
/// need to leave off the `liveValue` argument and instead provide the `liveValue` in your main
/// app target, as described in <doc:LivePreviewTest:Separating-interface-and-implementation>.
///
/// If you do not want to specify a `testValue`, then you can leave off the default value of the property as long as you supply
/// either a `liveValue` or `previewValue`:
///
/// ```swift
/// extension DependencyValues {
///   @DependencyEntry(liveValue: LiveAPIClient())
///   var apiClient: any APIClient
/// }
/// ```
///
/// - Parameters:
///   - keyName: An optional public key type name.
///   - liveValue: A live value.
///   - previewValue: A preview value.
@attached(accessor, names: named(get), named(set))
@attached(peer, names: arbitrary)
public macro DependencyEntry<LiveValue, PreviewValue>(
  liveValue: LiveValue = (),
  previewValue: PreviewValue = ()
) = #externalMacro(module: "DependenciesMacrosPlugin", type: "DependencyEntryMacro")

@attached(accessor, names: named(get), named(set))
@attached(peer, names: arbitrary)
public macro DependencyEntry<LiveValue, PreviewValue>(
  _ keyName: String,
  liveValue: LiveValue = (),
  previewValue: PreviewValue = ()
) = #externalMacro(module: "DependenciesMacrosPlugin", type: "DependencyEntryMacro")

@attached(accessor, names: named(get))
public macro _DependencyEntryDefaultValue() =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryDefaultValueMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck(_: () -> Void) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryIsolationCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck(_: @MainActor () -> Void) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryMainActorIsolationCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck<Root, Value: Sendable>(keyPath: KeyPath<Root, Value>) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryIsolationCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck<Root, Value>(keyPath: KeyPath<Root, Value>) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntrySendableCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck(client: () -> Void) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryIsolationCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro IsolationCheck(client: @MainActor () -> Void) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyClientMainActorCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro TypeCheck<Root, Value>(
  _: KeyPath<Root, Value>,
  liveValue: @autoclosure @MainActor () -> Value
) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryIsolationCheckMacro"
  )

@_documentation(visibility: private)
@freestanding(declaration)
public macro TypeCheck<Root, Value>(
  _: KeyPath<Root, Value>,
  previewValue: @autoclosure @MainActor () -> Value
) =
  #externalMacro(
    module: "DependenciesMacrosPlugin",
    type: "DependencyEntryIsolationCheckMacro"
  )
