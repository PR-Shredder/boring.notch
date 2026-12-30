//
//  LaunchAtLoginToggle.swift
//  boringNotch
//

import ServiceManagement
import SwiftUI

/// Unlike `LaunchAtLogin.Toggle`, says why macOS refused instead of silently switching back off.
struct LaunchAtLoginToggle: View {
    @State private var isOn = SMAppService.mainApp.status == .enabled
    @State private var failure: String?

    var body: some View {
        Toggle(isOn: Binding(get: { isOn }, set: { set($0) })) {
            Text("Launch at login")
            if let failure {
                Text(verbatim: failure)
            }
        }
        // It can also be changed in System Settings
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            isOn = SMAppService.mainApp.status == .enabled
            if isOn { failure = nil }
        }
    }

    private func set(_ enable: Bool) {
        failure = nil
        do {
            if enable {
                try Self.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            failure = error.localizedDescription
        }

        isOn = SMAppService.mainApp.status == .enabled
        if enable && !isOn {
            // Switched off there by the user, or refused: it can only be allowed or added by hand
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    static func register() throws {
        do {
            try SMAppService.mainApp.register()
        } catch {
            guard SMAppService.mainApp.status != .requiresApproval else { return }
            // Another copy of the app may have left an old entry behind
            try? SMAppService.mainApp.unregister()
            try SMAppService.mainApp.register()
        }
    }
}
