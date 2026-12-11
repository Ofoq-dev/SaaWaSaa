import ServiceManagement

/// Controls whether the app launches at login. Abstracted so tests can fake it.
protocol LoginItemService {
    var isEnabled: Bool { get }
    func register() throws
    func unregister() throws
}

struct SystemLoginItemService: LoginItemService {
    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    func register() throws {
        try SMAppService.mainApp.register()
        // macOS may require the user to approve the login item first.
        if SMAppService.mainApp.status == .requiresApproval {
            SMAppService.openSystemSettingsLoginItems()
        }
    }

    func unregister() throws {
        try SMAppService.mainApp.unregister()
    }
}
