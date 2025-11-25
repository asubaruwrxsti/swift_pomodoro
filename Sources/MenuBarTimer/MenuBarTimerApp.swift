import AppKit
import SwiftUI

@main
struct MenuBarTimerApp: App {
	@NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

	var body: some Scene {
		Settings {
			SettingsView()
		}
	}
}

final class AppDelegate: NSObject, NSApplicationDelegate {
	private var statusItemController: StatusItemController?

	func applicationDidFinishLaunching(_ notification: Notification) {
		NSApp.setActivationPolicy(.accessory)
		statusItemController = StatusItemController()
	}
}

struct SettingsView: View {
	var body: some View {
		VStack(spacing: 16) {
			Text("MenuBarTimer")
				.font(.title2)
			Text("This app lives in the menu bar. Use the status item menu to start timers.")
				.multilineTextAlignment(.center)
				.foregroundColor(.secondary)
		}
		.frame(width: 300, height: 120)
		.padding()
	}
}
