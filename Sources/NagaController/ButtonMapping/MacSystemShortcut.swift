import Cocoa
import Carbon.HIToolbox

struct SystemKeyStroke: Equatable {
    let keyCode: CGKeyCode
    let flags: CGEventFlags

    /// Keys whose hardware events always carry the Fn flag: the F keys and
    /// the navigation keys (Help, Forward Delete, Home, End, Page Up, Page
    /// Down, arrows). macOS stores their symbolic shortcuts with that flag,
    /// so Mission Control is Control-Up plus Fn, and ignores a synthetic key
    /// event without it. The flag classifies the key; it is not a held Fn key.
    static let functionKeyCodes: Set<Int> = [
        kVK_F1, kVK_F2, kVK_F3, kVK_F4, kVK_F5, kVK_F6, kVK_F7, kVK_F8, kVK_F9, kVK_F10,
        kVK_F11, kVK_F12, kVK_F13, kVK_F14, kVK_F15, kVK_F16, kVK_F17, kVK_F18, kVK_F19, kVK_F20,
        kVK_Help, kVK_ForwardDelete, kVK_Home, kVK_End, kVK_PageUp, kVK_PageDown,
        kVK_LeftArrow, kVK_RightArrow, kVK_DownArrow, kVK_UpArrow
    ]

    static func isFunctionKey(_ code: CGKeyCode) -> Bool { functionKeyCodes.contains(Int(code)) }

    var displayName: String {
        let modifiers: [(CGEventFlags, String)] = [
            (.maskControl, "ctrl"), (.maskAlternate, "alt"), (.maskShift, "shift"),
            (.maskCommand, "cmd"), (.maskSecondaryFn, "fn")
        ]
        let key = KeyboardKeyCatalog.current().first { $0.code == keyCode }
        return KeyStroke(key: key?.key ?? "", modifiers: modifiers.compactMap { flags.contains($0.0) ? $0.1 : nil },
                         keyCode: keyCode).formattedShortcut()
    }
}

struct MacSystemShortcut {
    let id: Int?
    private let fallback: SystemKeyStroke?

    init(id: Int? = nil, keyCode: Int? = nil, flags: CGEventFlags = []) {
        self.id = id
        fallback = keyCode.map { SystemKeyStroke(keyCode: CGKeyCode($0), flags: flags) }
    }

    func resolve(in preferences: [String: Any]) -> SystemKeyStroke? {
        guard let id, let entry = preferences[String(id)] else { return fallback }
        // Disabled or unassigned shortcuts must not fall back to an unrelated key combination.
        guard let entry = entry as? [String: Any], entry["enabled"] as? Bool == true,
              let value = entry["value"] as? [String: Any], value["type"] as? String == "standard",
              let parameters = value["parameters"] as? [Int], parameters.count == 3,
              (0..<128).contains(parameters[1]), parameters[2] >= 0 else { return nil }
        let code = CGKeyCode(parameters[1])
        let flags = CGEventFlags(rawValue: UInt64(parameters[2]))
        var modifiers: CGEventFlags = [.maskCommand, .maskShift, .maskControl, .maskAlternate, .maskSecondaryFn]
        // An arrow or F key's stored Fn is its intrinsic flag, which the key
        // event carries itself. Pressing a synthetic Fn key for it instead
        // can trigger the Globe key action.
        if SystemKeyStroke.isFunctionKey(code) { modifiers.remove(.maskSecondaryFn) }
        return SystemKeyStroke(keyCode: code, flags: flags.intersection(modifiers))
    }

    static func preferences() -> [String: Any] {
        UserDefaults.standard.persistentDomain(forName: "com.apple.symbolichotkeys")?["AppleSymbolicHotKeys"] as? [String: Any] ?? [:]
    }

    static func openSettings() {
        guard let url = URL(string: "x-apple.systempreferences:com.apple.preference.keyboard?Shortcuts") else { return }
        NSWorkspace.shared.open(url)
    }
}
