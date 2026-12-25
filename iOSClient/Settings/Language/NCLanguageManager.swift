// SPDX-FileCopyrightText: Nextcloud GmbH
// SPDX-FileCopyrightText: 2026 Viettel IDC
// SPDX-License-Identifier: GPL-3.0-or-later

import Foundation
import ObjectiveC
import SwiftUI
import UIKit

enum AppLanguage: String, CaseIterable, Identifiable {
    case system = ""
    case vietnamese = "vi"
    case english = "en"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .system:
            return NSLocalizedString("_language_system_", comment: "")
        case .vietnamese:
            return NSLocalizedString("_language_vietnamese_", comment: "")
        case .english:
            return NSLocalizedString("_language_english_", comment: "")
        }
    }

    var nativeName: String {
        switch self {
        case .system:
            return NSLocalizedString("_language_system_", comment: "")
        case .vietnamese:
            return "Tiếng Việt"
        case .english:
            return "English"
        }
    }
}

private var associatedLanguageBundleKey: UInt8 = 0

private final class LocalizedBundle: Bundle, @unchecked Sendable {
    override func localizedString(forKey key: String, value: String?, table tableName: String?) -> String {
        guard let bundle = objc_getAssociatedObject(self, &associatedLanguageBundleKey) as? Bundle else {
            return super.localizedString(forKey: key, value: value, table: tableName)
        }
        return bundle.localizedString(forKey: key, value: value, table: tableName)
    }
}

final class NCLanguageManager: ObservableObject, @unchecked Sendable {
    static let shared = NCLanguageManager()
    static let languageDidChangeNotification = Notification.Name("com.vn.viettelidc.workspace.languageDidChange")

    private let defaultsKey = "com.vn.viettelidc.workspace.appLanguage"
    private let swizzleOnce: Void = {
        object_setClass(Bundle.main, LocalizedBundle.self)
    }()

    @Published private(set) var currentLanguage: AppLanguage

    private init() {
        let saved = UserDefaults.standard.string(forKey: defaultsKey) ?? ""
        self.currentLanguage = AppLanguage(rawValue: saved) ?? .system
    }

    var preferredAcceptLanguage: String {
        switch currentLanguage {
        case .vietnamese:
            return "vi-VN,vi;q=0.9"
        case .english:
            return "en-US,en;q=0.9"
        case .system:
            return Locale.preferredLanguages.first ?? "vi-VN"
        }
    }

    func applySavedLanguage() {
        _ = swizzleOnce
        applyBundle(for: currentLanguage)
    }

    @MainActor
    func setLanguage(_ language: AppLanguage) {
        guard language != currentLanguage else { return }
        _ = swizzleOnce
        currentLanguage = language
        UserDefaults.standard.set(language.rawValue, forKey: defaultsKey)

        if language == .system {
            UserDefaults.standard.removeObject(forKey: "AppleLanguages")
        } else {
            UserDefaults.standard.set([language.rawValue], forKey: "AppleLanguages")
        }
        UserDefaults.standard.synchronize()

        applyBundle(for: language)
        NotificationCenter.default.post(name: Self.languageDidChangeNotification, object: language)
        reloadActiveInterface()
    }

    private func applyBundle(for language: AppLanguage) {
        let targetBundle: Bundle?
        if language == .system {
            targetBundle = nil
        } else if let path = Bundle.main.path(forResource: language.rawValue, ofType: "lproj") {
            targetBundle = Bundle(path: path)
        } else {
            targetBundle = nil
        }
        objc_setAssociatedObject(Bundle.main, &associatedLanguageBundleKey, targetBundle, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }

    @MainActor
    private func reloadActiveInterface() {
        for scene in UIApplication.shared.connectedScenes {
            guard let windowScene = scene as? UIWindowScene else { continue }
            for window in windowScene.windows {
                guard let tabBar = window.rootViewController as? NCMainTabBarController else { continue }
                tabBar.viewControllers?.forEach { vc in
                    if let nav = vc as? UINavigationController {
                        nav.viewControllers.forEach { $0.view.setNeedsLayout() }
                    }
                }
                if let items = tabBar.tabBar.items, !items.isEmpty {
                    let keys = ["_home_", "_favorites_", "_media_", "_activity_", "_more_"]
                    for (index, item) in items.enumerated() where index < keys.count {
                        item.title = NSLocalizedString(keys[index], comment: "")
                    }
                }
            }
        }
    }
}
