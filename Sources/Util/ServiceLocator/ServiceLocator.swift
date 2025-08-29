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

    func get<T>(_ type: T.Type) -> T {
        guard let result = getIfAvailable(T.self) else {
            preconditionFailure("Missing dependency \(type)")
        }

        return result
    }

    func newScope(_ configure: (ServiceManager) -> Void) -> ServiceLocator {
        let result = ServiceManager(parent: self)
        configure(result)
        return result
    }
}
