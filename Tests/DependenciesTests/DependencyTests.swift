@_spi(DependencyIdentity) @_spi(DependencyInstallation) import Dependencies
import XCTest

final class DependencyTests: XCTestCase {
  // NB: It doesn't seem possible to detect a test context from Wasm:
  //     https://github.com/swiftwasm/carton/issues/400
  #if os(WASI)
    override func invokeTest() {
      withDependencies {
        $0.context = .test
      } operation: {
        super.invokeTest()
      }
    }
  #endif

  func testExtendingLifetimeToChildModels() {
    @Dependency(\.int) var int: Int
    XCTAssertEqual(int, 42)
    XCTAssertEqual(42, Model().int)
    XCTAssertEqual("goodbye", Model().string)

    let model = withDependencies {
      $0.int = 1729
    } operation: {
      withDependencies {
        $0.string = "howdy"
      } operation: {
        Model()
      }
    }
    XCTAssertEqual(1729, model.int)
    XCTAssertEqual("howdy", model.string)
    withDependencies {
      $0.int = 0
      $0.string = "cya"
    } operation: {
      XCTAssertEqual(0, model.int)
      XCTAssertEqual("cya", model.string)
    }
    XCTAssertEqual(1729, model.int)
    XCTAssertEqual("howdy", model.string)

    let child = model.child()
    XCTAssertEqual(1729, child.int)
    XCTAssertEqual("howdy", child.string)
    withDependencies {
      $0.int = 0
      $0.string = "cya"
    } operation: {
      XCTAssertEqual(0, child.int)
      XCTAssertEqual("cya", child.string)
    }
    XCTAssertEqual(1729, child.int)
    XCTAssertEqual("howdy", child.string)

    let grandchild = child.child()
    XCTAssertEqual(1729, grandchild.int)
    XCTAssertEqual("howdy", grandchild.string)
    withDependencies {
      $0.int = 0
      $0.string = "cya"
    } operation: {
      XCTAssertEqual(0, grandchild.int)
      XCTAssertEqual("cya", grandchild.string)
    }
    XCTAssertEqual(1729, grandchild.int)
    XCTAssertEqual("howdy", grandchild.string)

    let greatGrandchild = withDependencies {
      $0.int = 9000
      $0.string = "cool"
    } operation: {
      grandchild.child()
    }
    XCTAssertEqual(9000, greatGrandchild.int)
    XCTAssertEqual("cool", greatGrandchild.string)
    withDependencies {
      $0.int = 0
      $0.string = "cya"
    } operation: {
      XCTAssertEqual(0, greatGrandchild.int)
      XCTAssertEqual("cya", greatGrandchild.string)
    }
    XCTAssertEqual(9000, greatGrandchild.int)
    XCTAssertEqual("cool", greatGrandchild.string)
  }

  func testInvalidScope() {
    #if DEBUG && !os(Linux) && !os(WASI) && !os(Windows)
      XCTExpectFailure {
        withDependencies(from: self) {}
      } issueMatcher: {
        $0.compactDescription == """
          failed - You are trying to propagate dependencies to a child model from a model with no \
          dependencies. To fix this, the given 'DependencyTests' must be returned from another \
          'withDependencies' closure, or the class must hold at least one '@Dependency' property.
          """
      }
    #endif
  }

  func testExtendingLifetimeToChildModels_Async() async {
    @Dependency(\.int) var int: Int
    XCTAssertEqual(int, 42)
    XCTAssertEqual(42, Model().int)
    XCTAssertEqual("goodbye", Model().string)

    let model = await withDependencies {
      await Task.yield()
      $0.int = 1729
    } operation: {
      await withDependencies {
        await Task.yield()
        $0.string = "howdy"
      } operation: { () -> Model in
        await Task.yield()
        return Model()
      }
    }
    XCTAssertEqual(1729, model.int)
    XCTAssertEqual("howdy", model.string)
    await withDependencies {
      $0.int = 0
      $0.string = "cya"
    } operation: {
      await Task.yield()
      XCTAssertEqual(0, model.int)
      XCTAssertEqual("cya", model.string)
    }
    XCTAssertEqual(1729, model.int)
    XCTAssertEqual("howdy", model.string)

    let child = await model.child()
    XCTAssertEqual(1729, child.int)
    XCTAssertEqual("howdy", child.string)
    await withDependencies {
      await Task.yield()
      $0.int = 0
      $0.string = "cya"
    } operation: {
      await Task.yield()
      XCTAssertEqual(0, child.int)
      XCTAssertEqual("cya", child.string)
    }
    XCTAssertEqual(1729, child.int)
    XCTAssertEqual("howdy", child.string)

    let grandchild = await child.child()
    XCTAssertEqual(1729, grandchild.int)
    XCTAssertEqual("howdy", grandchild.string)
    await withDependencies {
      await Task.yield()
      $0.int = 0
      $0.string = "cya"
    } operation: {
      await Task.yield()
      XCTAssertEqual(0, grandchild.int)
      XCTAssertEqual("cya", grandchild.string)
    }
    XCTAssertEqual(1729, grandchild.int)
    XCTAssertEqual("howdy", grandchild.string)

    let greatGrandchild = await withDependencies {
      await Task.yield()
      $0.int = 9000
      $0.string = "cool"
    } operation: {
      await grandchild.child()
    }
    XCTAssertEqual(9000, greatGrandchild.int)
    XCTAssertEqual("cool", greatGrandchild.string)
    await withDependencies {
      await Task.yield()
      $0.int = 0
      $0.string = "cya"
    } operation: {
      await Task.yield()
      XCTAssertEqual(0, greatGrandchild.int)
      XCTAssertEqual("cya", greatGrandchild.string)
    }
    XCTAssertEqual(9000, greatGrandchild.int)
    XCTAssertEqual("cool", greatGrandchild.string)
  }

  func testDependencyType() {
    struct MyDependency: TestDependencyKey {
      static var testValue: Int { 0 }
    }
    @Dependency(MyDependency.self) var int: Int

    XCTAssertEqual(int, 0)

    withDependencies {
      $0[MyDependency.self] = 42
    } operation: {
      XCTAssertEqual(int, 42)
    }
  }

  func testIsIdentical() {
    func dependency() -> Dependency<Int> { Dependency(\.int) }
    XCTAssertTrue(dependency().isIdentical(to: dependency()))
    XCTAssertFalse(dependency().isIdentical(to: Dependency(\.count)))
  }

  func testIsIdentical_DependencyKey() {
    func dependency() -> Dependency<Int> { Dependency(IntKey.self) }
    XCTAssertTrue(dependency().isIdentical(to: dependency()))
    XCTAssertTrue(dependency().isIdentical(to: Dependency(IntKey.self)))
    XCTAssertFalse(dependency().isIdentical(to: Dependency(CountKey.self)))
  }

  func testIsIdentical_CapturedValues() {
    func dependency() -> Dependency<Int> { Dependency(\.int) }
    let captured = DependencyValues._current
    let restored = withDependencies {
      $0 = captured
    } operation: {
      dependency()
    }
    let overridden = withDependencies {
      $0.int = 1729
    } operation: {
      dependency()
    }
    let overriddenAgain = withDependencies {
      $0.int = 1729
    } operation: {
      dependency()
    }
    XCTAssertTrue(dependency().isIdentical(to: restored))
    XCTAssertFalse(dependency().isIdentical(to: overridden))
    XCTAssertFalse(overridden.isIdentical(to: overriddenAgain))
  }

  func testIsIdentical_CapturedValuesInTask() async {
    func dependency() -> Dependency<Int> { Dependency(\.int) }
    let inherited = await Task { dependency() }.value
    let overridden = await withDependencies {
      $0.int = 1729
    } operation: {
      await Task { dependency() }.value
    }
    XCTAssertTrue(dependency().isIdentical(to: inherited))
    XCTAssertFalse(dependency().isIdentical(to: overridden))
  }

  func testIsIdentical_InstalledValues() {
    func dependency() -> Dependency<Int> { Dependency(\.int) }
    let values = DependencyValues._current
    var installed = dependency()
    installed.install(values)
    var installedAgain = dependency()
    installedAgain.install(values)
    XCTAssertTrue(installed.isIdentical(to: installedAgain))
    XCTAssertFalse(installed.isIdentical(to: dependency()))
  }
}

private class Model {
  @Dependency(\.int) var int
  @Dependency(\.string) var string
  func child() -> Model {
    withDependencies(from: self) {
      Model()
    }
  }
  func child() async -> Model {
    await withDependencies(from: self) {
      await Task.yield()
      return Model()
    }
  }
}

extension DependencyValues {
  fileprivate var int: Int {
    get { self[IntKey.self] }
    set { self[IntKey.self] = newValue }
  }
}

private enum IntKey: DependencyKey {
  static let liveValue = -1
  static let testValue = 42
}

extension DependencyValues {
  fileprivate var string: String {
    get { self[StringKey.self] }
    set { self[StringKey.self] = newValue }
  }
}

private enum StringKey: DependencyKey {
  static let liveValue = "hello"
  static let testValue = "goodbye"
}

extension DependencyValues {
  fileprivate var count: Int {
    get { self[CountKey.self] }
    set { self[CountKey.self] = newValue }
  }
}

private enum CountKey: DependencyKey {
  static let liveValue = -1
  static let testValue = 0
}
