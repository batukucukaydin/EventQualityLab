import SwiftUI

// MARK: - EventQualityLabApp

/// App entry point.
///
/// Configures the analytics engine based on launch arguments
/// and sets up the navigation root.
@main
struct EventQualityLabApp: App {

    init() {
        configureAnalytics()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }

    // MARK: - Configuration

    private func configureAnalytics() {
        let config = EventLoggerConfiguration.fromLaunchArguments()
        let logger = EventLogger.shared

        logger.configure(config)

        // Set up mock network client
        if config.useMockNetwork {
            logger.analyticsClient = MockAnalyticsClient()
        }

        // Reset recorder if requested (for clean UI test runs)
        if config.shouldResetOnLaunch {
            Task {
                await logger.recorder.reset()
            }
        }

        print("📊 EventQualityLab initialized — schema v\(logger.schemaVersion), ui_testing=\(config.isUITesting)")
    }
}
