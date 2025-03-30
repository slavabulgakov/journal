// periphery:ignore
@MainActor
protocol ServiceLocator: AnyObject {
    func get<T>(_ type: T.Type) -> T
    func getIfAvailable<T>(_ type: T.Type) -> T?
}

// periphery:ignore
extension ServiceLocator {
   func get<T>() -> T {
       get(T.self)
   }

   func get<T>() -> T? {
       getIfAvailable(T.self)
   }
}
