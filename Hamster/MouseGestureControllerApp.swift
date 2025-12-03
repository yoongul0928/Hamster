import SwiftUI
import Cocoa

@main
struct MouseGestureControllerApp {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.run()
    }
}

class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    private var gesturesEnabledMenuItem: NSMenuItem!
    private var launchAtLoginMenuItem: NSMenuItem!
    private var permissionCheckTimer: Timer?
    
    private let launchAgentName = "com.hamster.app.plist"
    private var launchAgentUrl: URL? {
        guard let libraryDir = FileManager.default.urls(for: .libraryDirectory, in: .userDomainMask).first else {
            return nil
        }
        return libraryDir.appendingPathComponent("LaunchAgents").appendingPathComponent(launchAgentName)
    }

    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.accessory)
        
        createMenuBarItem()
        updateStatusIcon()
        
        if !AXIsProcessTrusted() {
            checkAccessibilityPermissions()
        }
        
        MouseEventMonitor.shared.startMonitoring()
        
        print("Hamster app started")
    }

    func applicationDidBecomeActive(_ notification: Notification) {
        permissionCheckTimer?.invalidate()
        permissionCheckTimer = nil
        
        if !MouseEventMonitor.shared.isRunning && AXIsProcessTrusted() {
            print("Accessibility permissions were granted. Starting the monitor now.")
            MouseEventMonitor.shared.startMonitoring()
        }
    }
    
    private func checkAccessibilityPermissions() {
        DispatchQueue.main.async {
            let alert = NSAlert()
            alert.messageText = "접근성 권한 필요"
            alert.informativeText = "마우스 제스처가 작동하려면 접근성 권한이 필요합니다.\n\n시스템 환경설정 > 보안 및 개인정보 보호 > 개인정보 보호 > 접근성에서 이 앱을 허용해주세요."
            alert.addButton(withTitle: "시스템 환경설정 열기")
            alert.addButton(withTitle: "나중에")
            
            if alert.runModal() == .alertFirstButtonReturn {
                let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
                NSWorkspace.shared.open(url)
                self.startPollingForPermissions()
            }
        }
    }
    
    private func startPollingForPermissions() {
        permissionCheckTimer?.invalidate()
        print("Starting to poll for accessibility permissions...")
        permissionCheckTimer = Timer.scheduledTimer(timeInterval: 1.0, target: self, selector: #selector(self.pollForPermissions), userInfo: nil, repeats: true)
    }
    
    @objc private func pollForPermissions() {
        print("Polling for permissions...")
        if AXIsProcessTrusted() {
            print("Permissions granted! Stopping poll timer.")
            permissionCheckTimer?.invalidate()
            permissionCheckTimer = nil
            
            DispatchQueue.main.async {
                if !MouseEventMonitor.shared.isRunning {
                    print("Starting monitor from poll.")
                    MouseEventMonitor.shared.startMonitoring()
                }
            }
        }
    }
    
    func applicationWillTerminate(_ notification: Notification) {
        MouseEventMonitor.shared.stopMonitoring()
    }
    
    private func createMenuBarItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem?.button?.toolTip = "Hamster"
        
        let menu = NSMenu()
        
        gesturesEnabledMenuItem = NSMenuItem(title: "Gestures Enabled", action: #selector(toggleGestures), keyEquivalent: "")
        gesturesEnabledMenuItem.state = .on
        menu.addItem(gesturesEnabledMenuItem)
        
        launchAtLoginMenuItem = NSMenuItem(title: "Launch at Login", action: #selector(toggleLaunchAtLogin), keyEquivalent: "")
        if let url = launchAgentUrl, FileManager.default.fileExists(atPath: url.path) {
            launchAtLoginMenuItem.state = .on
        } else {
            launchAtLoginMenuItem.state = .off
        }
        menu.addItem(launchAtLoginMenuItem)
        
        menu.addItem(NSMenuItem.separator())
        
        let quitItem = NSMenuItem(title: "Quit", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
        menu.addItem(quitItem)
        
        statusItem?.menu = menu
    }
    
    @objc private func toggleGestures() {
        gesturesEnabledMenuItem.state = (gesturesEnabledMenuItem.state == .on) ? .off : .on
        let isEnabled = (gesturesEnabledMenuItem.state == .on)
        MouseEventMonitor.shared.isEnabled = isEnabled
        updateStatusIcon()
        print("Gestures enabled: \(isEnabled)")
    }
    
    @objc private func toggleLaunchAtLogin() {
        let shouldEnable = launchAtLoginMenuItem.state == .off
        launchAtLoginMenuItem.state = shouldEnable ? .on : .off
        updateLaunchAgent(enable: shouldEnable)
    }
    
    private func updateLaunchAgent(enable: Bool) {
        guard let url = launchAgentUrl else {
            print("Error: Could not construct Launch Agent URL")
            return
        }

        if enable {
            guard let executablePath = Bundle.main.executablePath else {
                print("Error: Could not find executable path")
                return
            }
            
            let plistContent = """
            <?xml version="1.0" encoding="UTF-8"?>
            <!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
            <plist version="1.0">
            <dict>
                <key>Label</key>
                <string>\(launchAgentName.dropLast(6))</string>
                <key>ProgramArguments</key>
                <array>
                    <string>\(executablePath)</string>
                </array>
                <key>RunAtLoad</key>
                <true/>
            </dict>
            </plist>
            """
            
            do {
                try plistContent.write(to: url, atomically: true, encoding: .utf8)
                print("Created Launch Agent at \(url.path)")
            } catch {
                print("Error: Failed to create Launch Agent: \(error)")
            }
        } else {
            do {
                if FileManager.default.fileExists(atPath: url.path) {
                    try FileManager.default.removeItem(at: url)
                    print("Removed Launch Agent from \(url.path)")
                }
            }
            catch {
                print("Error: Failed to remove Launch Agent: \(error)")
            }
        }
    }
    
    private func updateStatusIcon() {
        guard let button = statusItem?.button else { return }
        
        if #available(macOS 11.0, *) {
            if gesturesEnabledMenuItem.state == .on {
                button.image = NSImage(systemSymbolName: "magicmouse.fill", accessibilityDescription: "Gestures Enabled")
            } else {
                button.image = NSImage(systemSymbolName: "magicmouse", accessibilityDescription: "Gestures Disabled")
            }
        } else {
            if gesturesEnabledMenuItem.state == .on {
                button.image = NSImage(named: NSImage.touchBarGetInfoTemplateName)
            } else {
                button.image = NSImage(named: NSImage.touchBarRecordStopTemplateName)
            }
        }
    }
    
    @objc private func openSettings() {
        print("Settings menu clicked")
    }
}