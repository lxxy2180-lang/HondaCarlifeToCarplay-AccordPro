import Foundation

/// Display presets tailored for Honda CONNECT 3.0 10.25" ultrawide (1920x720) and standard screens.
enum CarLifeDisplayPreset: String, CaseIterable, Equatable {
    case accordUltrawide = "1920x720"
    case accordComfort = "1600x600"
    case hd720 = "1280x720"

    var width: Int {
        switch self {
        case .accordUltrawide: return 1920
        case .accordComfort: return 1600
        case .hd720: return 1280
        }
    }

    var height: Int {
        switch self {
        case .accordUltrawide: return 720
        case .accordComfort: return 600
        case .hd720: return 720
        }
    }

    /// Physical display width in mm reported to iOS CarPlay so UI DPI and multi-column layout scale cleanly.
    var widthPhysicalMM: Int {
        switch self {
        case .accordUltrawide: return 240
        case .accordComfort: return 208
        case .hd720: return 200
        }
    }

    var title: String {
        switch self {
        case .accordUltrawide: return "1920 × 720（雅阁 10.25 寸原生满屏）"
        case .accordComfort: return "1600 × 600（雅阁宽屏大图标）"
        case .hd720: return "1280 × 720（标准 16:9）"
        }
    }

    var shortLabel: String { "\(width) × \(height)" }
}

enum CarLifeFrameRatePreset: Int, CaseIterable, Equatable {
    case fps60 = 60
    case fps30 = 30

    var title: String {
        switch self {
        case .fps60: return "60 FPS（高刷丝滑）"
        case .fps30: return "30 FPS（标准省电）"
        }
    }

    var shortLabel: String { "\(rawValue) FPS" }
}

/// Driving defaults are shared by the real model and the host regression tests.
enum CarLifeDrivingPolicy {
    static let width = 1280
    static let height = 720
    static let backgroundMigrationKey = "background.driving.v093"
    static let accordProMigrationKey = "accord.pro.migration.v100"

    static func backgroundEnabled(in defaults: UserDefaults) -> Bool {
        // 0.9.2 persisted the old default false. Migrate it once rather than preserving the
        // known lock/background failure forever; later explicit choices remain respected.
        if !defaults.bool(forKey: backgroundMigrationKey) {
            defaults.set(true, forKey: "backgroundEnabled")
            defaults.set(true, forKey: backgroundMigrationKey)
        }
        return defaults.bool(forKey: "backgroundEnabled")
    }

    static func applyAccordProMigrationIfNeeded(in defaults: UserDefaults) {
        guard !defaults.bool(forKey: accordProMigrationKey) else { return }
        if defaults.string(forKey: "display.preset") == nil {
            defaults.set(CarLifeDisplayPreset.accordUltrawide.rawValue, forKey: "display.preset")
        }
        if defaults.object(forKey: "display.fps") == nil {
            defaults.set(CarLifeFrameRatePreset.fps60.rawValue, forKey: "display.fps")
        }
        // Experimental 0.35s lyric marquee floods the USB control lane and causes audio/video stutter.
        defaults.set(false, forKey: "usbLyric.scroll")
        defaults.set(true, forKey: accordProMigrationKey)
    }
}
