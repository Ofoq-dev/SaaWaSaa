import Combine

/// Local view state held via `@StateObject`, used instead of `@State`.
///
/// Since the macOS 27 SDK, `@State` is a macro whose implementation (`SwiftUIMacros`)
/// ships only with Xcode, so it fails to compile with the Command Line Tools alone.
/// `@StateObject` is still a plain property wrapper and keeps the project Xcode-free.
final class ViewState<Value>: ObservableObject {
    @Published var value: Value

    init(_ value: Value) {
        self.value = value
    }
}
