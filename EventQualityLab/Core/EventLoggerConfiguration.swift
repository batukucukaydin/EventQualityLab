import Foundation

// MARK: - EventLoggerConfiguration

/// Configuration for the analytics event logger.
///
/// Controls validation behavior, debug assertions, and export settings.
/// Use `fromLaunchArguments()` to automatically configure from launch args.
struct EventLoggerConfiguration {
    /// When `true`, unknown keys in payloads cause validation failure.
    var strictMode: Bool = true

    /// When `true`, invalid events trigger `assertionFailure` in DEBUG.
    /// Set to `false` in tests to prevent crashes.
    var debugAssertsEnabled: Bool = true

    /// Indicates the app is running inside a UI test harness.
    var isUITesting: Bool = false

    /// When `true`, clears all recorded events on app launch.
    var shouldResetOnLaunch: Bool = false

    /// When `true`, uses mock analytics network client.
    var useMockNetwork: Bool = true

    // MARK: - Factory

    /// Creates configuration by reading `ProcessInfo` launch arguments.
    ///
    /// Recognized arguments:
    /// - `-ui_testing`: Enables UI test mode, disables assertions, forces mock network.
    /// - `-reset_events_on_launch`: Resets event recorder at startup.
    static func fromLaunchArguments() -> EventLoggerConfiguration {
        let args = ProcessInfo.processInfo.arguments
        var config = EventLoggerConfiguration()

        if args.contains("-ui_testing") {
            config.isUITesting = true
            config.debugAssertsEnabled = false
            config.useMockNetwork = true
        }

        if args.contains("-reset_events_on_launch") {
            config.shouldResetOnLaunch = true
        }

        return config
    }
}
