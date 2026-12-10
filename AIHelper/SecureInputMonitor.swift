import AppKit
import Carbon
import Combine
import SwiftUI
import os.log

private let logger = Logger(subsystem: "com.aihelper.app", category: "HyperKey")

/// Whether macOS Secure Input is keeping the Hyper Key from seeing the keyboard.
///
/// While any app has Secure Input on (a focused password field, Terminal's "Secure
/// Keyboard Entry", the lock screen), macOS delivers no key events to event taps. Caps
/// Lock is still remapped to F18, but the tap never sees it, so Caps Lock shortcuts do
/// nothing — with the tap installed, the remap in place and every permission granted.
enum SecureInputStatus: Equatable {
    case clear
    /// Secure Input is on right now. `app` is the process macOS names for it: in practice
    /// the app in front when it came on, which for a password field is the app that has it.
    /// macOS offers no way to ask who really called `EnableSecureEventInput`, so the name
    /// is a pointer, not proof — the wording below says "usually".
    case blocking(app: String?)
    /// It was on until `endedAt`, a moment ago. Most apps release Secure Input as soon as
    /// their window loses focus, so by the time AIHelper's popover or Settings is open the
    /// block is usually already over; this is what explains "it just didn't work".
    case recentlyBlocked(app: String?, endedAt: Date)

    var title: String? {
        switch self {
        case .clear: return nil
        case .blocking: return "Hyper Key paused"
        case .recentlyBlocked: return "Hyper Key was paused a moment ago"
        }
    }

    var explanation: String? {
        switch self {
        case .clear:
            return nil
        case .blocking(let app):
            return "Secure Input is on — usually a focused password field\(Self.location(app)). "
                + "macOS hides every keystroke from other apps until it is released, so Caps Lock shortcuts do nothing."
        case .recentlyBlocked(let app, _):
            return "Secure Input was on — usually a focused password field\(Self.location(app)) — "
                + "and macOS hid the keyboard from AIHelper meanwhile. Caps Lock shortcuts work again now."
        }
    }

    private static func location(_ app: String?) -> String {
        app.map { " in \($0)" } ?? ""
    }
}

/// Turns a stream of "is Secure Input on, and who holds it" readings into a
/// `SecureInputStatus`. Pure, so the timing rules can be tested without the system.
struct SecureInputTracker: Equatable {
    /// How long a finished block is still worth explaining.
    static let recentWindow: TimeInterval = 120

    private(set) var isBlocking = false
    private(set) var app: String?
    private(set) var endedAt: Date?
    private var rememberWhenOver = true

    init(lastApp: String? = nil, lastEndedAt: Date? = nil) {
        app = lastApp
        endedAt = lastEndedAt
    }

    /// Feed one reading. `remember` is false for blocks nobody needs explained afterwards
    /// (the lock screen holds Secure Input every time the Mac is locked).
    mutating func observe(enabled: Bool, app holder: String?, remember: Bool = true, now: Date) {
        if enabled {
            if !isBlocking {
                isBlocking = true
                app = holder
            } else if let holder {
                app = holder
            }
            endedAt = nil
            rememberWhenOver = remember
        } else if isBlocking {
            isBlocking = false
            if rememberWhenOver {
                endedAt = now
            } else {
                app = nil
            }
        } else if let ended = endedAt, now.timeIntervalSince(ended) > Self.recentWindow {
            endedAt = nil
            app = nil
        }
    }

    func status(now: Date) -> SecureInputStatus {
        if isBlocking { return .blocking(app: app) }
        if let endedAt, now.timeIntervalSince(endedAt) <= Self.recentWindow, now >= endedAt {
            return .recentlyBlocked(app: app, endedAt: endedAt)
        }
        return .clear
    }
}

/// Watches Secure Input while the Hyper Key is armed and publishes what it means for it.
/// Main thread only, like `HyperKeyManager`.
final class SecureInputMonitor: ObservableObject {
    static let shared = SecureInputMonitor()

    static let lastAppKey = "hyperkey_secure_input_last_app"
    static let lastEndedAtKey = "hyperkey_secure_input_last_ended_at"

    @Published private(set) var status: SecureInputStatus = .clear

    private var tracker: SecureInputTracker
    private var timer: Timer?
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // The last block survives a relaunch: restarting AIHelper is the first thing
        // anyone tries when the Hyper Key stops responding.
        let endedAt = defaults.object(forKey: Self.lastEndedAtKey) as? Date
        tracker = SecureInputTracker(lastApp: defaults.string(forKey: Self.lastAppKey), lastEndedAt: endedAt)
        status = tracker.status(now: Date())
    }

    func start() {
        guard timer == nil else { return }
        let timer = Timer(timeInterval: 1, repeats: true) { [weak self] _ in self?.poll() }
        timer.tolerance = 0.5
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
        poll()
    }

    func stop() {
        guard timer != nil else { return }
        timer?.invalidate()
        timer = nil
        // Nothing is watching any more, so a block in progress must not stay "on" forever.
        // What was learned is kept: switching the Hyper Key off and on again is the second
        // thing anyone tries, and the explanation should still be there afterwards.
        let now = Date()
        tracker.observe(enabled: false, app: nil, now: now)
        publish(now: now)
    }

    private func poll() {
        let reading = Self.readSystem()
        let wasBlocking = tracker.isBlocking
        let now = Date()
        tracker.observe(enabled: reading.enabled, app: reading.app, remember: reading.remember, now: now)

        if tracker.isBlocking != wasBlocking {
            if tracker.isBlocking {
                logger.info("Secure Input on (holder: \(reading.app ?? "unknown", privacy: .public)) — hyper key paused")
            } else {
                logger.info("Secure Input off — hyper key resumed")
                if let endedAt = tracker.endedAt {
                    defaults.set(endedAt, forKey: Self.lastEndedAtKey)
                    defaults.set(tracker.app, forKey: Self.lastAppKey)
                }
            }
            // A Caps Lock press or release that fell inside the block never reached the
            // tap; do not let a stale "held" state add modifiers to ordinary typing.
            HyperKeyManager.shared.secureInputDidChange()
        }
        publish(now: now)
    }

    private func publish(now: Date) {
        let new = tracker.status(now: now)
        if new != status { status = new }
    }

    // MARK: - System probe

    struct Reading: Equatable {
        let enabled: Bool
        let app: String?
        let remember: Bool
    }

    /// Reads the live state: is Secure Input on, and which process does macOS name for it.
    ///
    /// Two holders are reported but not remembered once they let go, because nobody needs
    /// them explained afterwards: the lock screen (on every lock) and AIHelper itself (its
    /// own API key field). They still count while they last, so a holder that gets stuck
    /// is named instead of hidden.
    static func readSystem() -> Reading {
        guard IsSecureEventInputEnabled() else { return Reading(enabled: false, app: nil, remember: true) }

        let session = CGSessionCopyCurrentDictionary() as? [String: Any]
        guard let pid = (session?["kCGSSessionSecureInputPID"] as? NSNumber)?.int32Value else {
            return Reading(enabled: true, app: nil, remember: true)
        }
        if pid == ProcessInfo.processInfo.processIdentifier {
            // macOS also names the app in front when a background process switched Secure
            // Input on, so being named is only believed while a password field of ours
            // really has focus.
            return ownSecureFieldHasFocus
                ? Reading(enabled: true, app: "AIHelper", remember: false)
                : Reading(enabled: true, app: nil, remember: true)
        }

        let running = NSRunningApplication(processIdentifier: pid)
        let isLockScreen = running?.bundleIdentifier == "com.apple.loginwindow" || processName(pid) == "loginwindow"
        return Reading(
            enabled: true,
            app: isLockScreen ? "the login window" : (running?.localizedName ?? processName(pid)),
            remember: !isLockScreen
        )
    }

    private static var ownSecureFieldHasFocus: Bool {
        guard let editor = NSApp?.keyWindow?.firstResponder as? NSTextView else { return false }
        return editor.delegate is NSSecureTextField
    }

    private static func processName(_ pid: pid_t) -> String? {
        var buffer = [CChar](repeating: 0, count: 256)
        guard proc_name(pid, &buffer, UInt32(buffer.count)) > 0 else { return nil }
        let name = String(cString: buffer)
        return name.isEmpty ? nil : name
    }
}

/// Says why Caps Lock shortcuts are not responding (or just were not). Draws nothing while
/// the Hyper Key is off or unaffected.
struct SecureInputNotice: View {
    /// A tinted box for the popover; plain rows inside a settings form.
    var boxed = true

    @ObservedObject private var monitor = SecureInputMonitor.shared
    @AppStorage(HyperKeyManager.enabledKey) private var hyperKeyEnabled = true

    var body: some View {
        if hyperKeyEnabled {
            SecureInputNoticeBody(status: monitor.status, boxed: boxed)
        }
    }
}

struct SecureInputNoticeBody: View {
    let status: SecureInputStatus
    var boxed = true

    private var isLive: Bool {
        if case .blocking = status { return true }
        return false
    }

    var body: some View {
        if let title = status.title, let explanation = status.explanation {
            HStack(alignment: .top, spacing: 8) {
                Image(systemName: "lock.fill")
                    .foregroundColor(isLive ? .orange : .secondary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.caption)
                        .fontWeight(.semibold)
                    Text(explanation)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                Spacer(minLength: 0)
            }
            .padding(boxed ? 8 : 0)
            .background(boxed ? Color.orange.opacity(isLive ? 0.1 : 0.05) : Color.clear)
            .cornerRadius(boxed ? 6 : 0)
            .accessibilityElement(children: .combine)
        }
    }
}
