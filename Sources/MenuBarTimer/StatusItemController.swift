import AppKit
import UserNotifications

final class StatusItemController: NSObject {
	private enum TimerMode: Int {
		case pomodoro = 25
		case shortBreak = 5
		case longBreak = 15
	}

	private let statusItem: NSStatusItem
	private lazy var menu: NSMenu = buildMenu()
	private var countdownTimer: Timer?
	private var remainingSeconds: Int = 0 {
		didSet { updateTitle() }
	}
	private var initialSeconds: Int = 0
	private let formatter: DateComponentsFormatter = {
		let formatter = DateComponentsFormatter()
		formatter.allowedUnits = [.minute, .second]
		formatter.zeroFormattingBehavior = [.pad]
		return formatter
	}()
	private var notificationCenter: UNUserNotificationCenter? {
		let bundleURL = Bundle.main.bundleURL
		guard bundleURL.pathExtension == "app" else { return nil }
		return UNUserNotificationCenter.current()
	}

	override init() {
		statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
		super.init()
		requestNotificationPermission()
		statusItem.button?.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
		statusItem.button?.imagePosition = .imageLeft
		statusItem.menu = menu
		reset()
	}

	private func buildMenu() -> NSMenu {
		let menu = NSMenu()
		menu.autoenablesItems = false

		menu.addItem(
			makeMenuItem(title: "Start Pomodoro (25m)", action: #selector(startPomodoro), key: "p"))
		menu.addItem(
			makeMenuItem(
				title: "Start Short Break (5m)", action: #selector(startShortBreak), key: "s"))
		menu.addItem(
			makeMenuItem(
				title: "Start Long Break (15m)", action: #selector(startLongBreak), key: "l"))
		menu.addItem(NSMenuItem.separator())
		menu.addItem(makeMenuItem(title: "Pause", action: #selector(pause), key: " "))
		menu.addItem(makeMenuItem(title: "Resume", action: #selector(resume), key: "r"))
		menu.addItem(makeMenuItem(title: "Reset", action: #selector(resetTimer), key: "0"))
		menu.addItem(NSMenuItem.separator())
		menu.addItem(makeMenuItem(title: "Quit MenuBarTimer", action: #selector(quit), key: "q"))
		return menu
	}

	private func makeMenuItem(title: String, action: Selector, key: String) -> NSMenuItem {
		let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
		item.target = self
		return item
	}

	private func updateTitle() {
		let glyph = "🍅"
		if remainingSeconds > 0 {
			let formatted = formatter.string(from: TimeInterval(remainingSeconds)) ?? "--:--"
			statusItem.button?.title = "\(glyph) \(formatted)"
		} else {
			statusItem.button?.title = "\(glyph) Ready"
		}
		updateMenuState()
	}

	private func updateMenuState() {
		let isRunning = countdownTimer != nil
		menu.item(withTitle: "Pause")?.isEnabled = isRunning
		menu.item(withTitle: "Resume")?.isEnabled =
			!isRunning && remainingSeconds > 0 && remainingSeconds < initialSeconds
		menu.item(withTitle: "Reset")?.isEnabled = remainingSeconds > 0 || initialSeconds > 0
	}

	private func start(duration: TimerMode) {
		start(durationInMinutes: duration.rawValue)
	}

	private func start(durationInMinutes: Int) {
		countdownTimer?.invalidate()
		initialSeconds = durationInMinutes * 60
		remainingSeconds = initialSeconds
		scheduleTimer()
	}

	private func scheduleTimer() {
		countdownTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
			self?.tick()
		}
		RunLoop.current.add(countdownTimer!, forMode: .common)
		updateMenuState()
	}

	private func tick() {
		guard remainingSeconds > 0 else {
			finishTimer()
			return
		}
		remainingSeconds -= 1
	}

	private func finishTimer() {
		countdownTimer?.invalidate()
		countdownTimer = nil
		remainingSeconds = 0
		initialSeconds = 0
		notifyCompletion()
	}

	private func notifyCompletion() {
		guard let center = notificationCenter else {
			highlightStatusItem()
			return
		}
		center.getNotificationSettings { [weak self] settings in
			guard let self else { return }
			if settings.authorizationStatus == .authorized
				|| settings.authorizationStatus == .provisional
			{
				let content = UNMutableNotificationContent()
				content.title = "Timer Complete"
				content.body = "Your countdown finished."

				let request = UNNotificationRequest(
					identifier: UUID().uuidString,
					content: content,
					trigger: nil
				)
				center.add(request, withCompletionHandler: nil)
			} else {
				self.highlightStatusItem()
			}
		}
	}

	@objc private func startPomodoro() {
		start(duration: .pomodoro)
	}

	@objc private func startShortBreak() {
		start(duration: .shortBreak)
	}

	@objc private func startLongBreak() {
		start(duration: .longBreak)
	}

	@objc private func pause() {
		countdownTimer?.invalidate()
		countdownTimer = nil
		updateMenuState()
	}

	@objc private func resume() {
		guard countdownTimer == nil, remainingSeconds > 0 else { return }
		scheduleTimer()
	}

	@objc private func resetTimer() {
		reset()
	}

	private func reset() {
		countdownTimer?.invalidate()
		countdownTimer = nil
		initialSeconds = 0
		remainingSeconds = 0
		updateTitle()
	}

	@objc private func quit() {
		NSApp.terminate(nil)
	}

	private func requestNotificationPermission() {
		guard let center = notificationCenter else { return }
		center.requestAuthorization(options: [.alert, .sound]) { [weak self] granted, error in
			if let error {
				NSLog(
					"MenuBarTimer notification authorization failed: \(error.localizedDescription)")
			}
			if !granted {
				self?.highlightStatusItem()
			}
		}
	}

	private func highlightStatusItem() {
		DispatchQueue.main.async {
			NSApp.requestUserAttention(.criticalRequest)
		}
	}
}
