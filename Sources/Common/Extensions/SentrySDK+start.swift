import Sentry

extension SentrySDK {
    static func start() {
        guard let sentryDSN = Constants.sentryDSN else {
            preconditionFailure("Sentry DSN is not configured")
        }
        SentrySDK.start { options in
            options.dsn = sentryDSN
        }
    }
}
