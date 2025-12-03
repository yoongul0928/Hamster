import Cocoa
import OSAKit
import CoreGraphics

class SystemController {
    
    func showMissionControl() {
        let script = """
        tell application "System Events"
            key code 160
        end tell
        """
        executeAppleScript(script)
        print("Mission Control executed")
    }
    
    private func simulateKeyPress(keyCode: CGKeyCode, flags: CGEventFlags = []) {
        let keyDown = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: true)
        let keyUp = CGEvent(keyboardEventSource: nil, virtualKey: keyCode, keyDown: false)
        
        keyDown?.flags = flags
        keyUp?.flags = flags
        
        keyDown?.post(tap: .cghidEventTap)
        keyUp?.post(tap: .cghidEventTap)
    }
    
    // 대안 방법: Dock을 통한 Mission Control 실행
    func showMissionControlAlternative() {
        let script = """
        tell application "System Events"
            tell process "Dock"
                tell list 1
                    click button 1
                end tell
            end tell
        end tell
        """
        executeAppleScript(script)
        print("Mission Control alternative method executed")
    }
    
    func switchToNextDesktop() {
        let script = """
        tell application "System Events"
            key code 124 using control down
        end tell
        """
        executeAppleScript(script)
    }
    
    func switchToPreviousDesktop() {
        let script = """
        tell application "System Events"
            key code 123 using control down
        end tell
        """
        executeAppleScript(script)
    }
    
    func showLaunchpad() {
        let script = """
        tell application "System Events"
            key code 131
        end tell
        """
        executeAppleScript(script)
    }
    
    func showDesktop() {
        let script = """
        tell application "System Events"
            key code 103
        end tell
        """
        executeAppleScript(script)
    }
    
    func zoomIn(at location: CGPoint = CGPoint(x: 500, y: 400)) {
        simulatePinchGesture(magnification: 0.15, at: location)
        print("Pinch Zoom In executed")
    }
    
    func zoomOut(at location: CGPoint = CGPoint(x: 500, y: 400)) {
        simulatePinchGesture(magnification: -0.15, at: location)
        print("Pinch Zoom Out executed")
    }
    
    // MARK: - Pinch Gesture Simulation
    
    private func simulatePinchGesture(magnification: CGFloat, at location: CGPoint) {
        // CGEventSource 생성
        guard let eventSource = CGEventSource(stateID: .hidSystemState) else {
            print("Failed to create event source")
            return
        }
        
        // 빈 CGEvent 생성
        guard let event = CGEvent(source: eventSource) else {
            print("Failed to create CGEvent")
            return
        }
        
        // 이벤트 타입을 NSEventTypeMagnify(30)로 설정
        event.type = CGEventType(rawValue: 30)! // NSEventTypeMagnify
        
        // 이벤트 위치 설정
        event.location = location
        
        // 타임스탬프 설정 (현재 시간)
        let timestamp = CGEventTimestamp(mach_absolute_time())
        event.timestamp = timestamp
        
        // Magnification 값 설정 (kCGEventFieldMagnificationValue)
        event.setDoubleValueField(.init(rawValue: 109)!, value: Float64(magnification))
        
        // Phase 설정 (kCGEventFieldPhase) - .changed
        event.setIntegerValueField(.init(rawValue: 132)!, value: Int64(NSEvent.Phase.changed.rawValue))
        
        // 이벤트 전송
        event.post(tap: .cghidEventTap)
        
        print("Pinch gesture simulated: magnification=\(magnification) at (\(location.x), \(location.y))")
    }
    
    
    private func executeAppleScript(_ scriptSource: String) {
        guard let language = OSALanguage(forName: "AppleScript") else {
            print("Failed to create AppleScript language")
            return
        }
        
        let appleScript = OSAScript(source: scriptSource, language: language)
        
        var error: NSDictionary?
        let result = appleScript.executeAndReturnError(&error)
        
        if let error = error {
            print("AppleScript error: \(error)")
        } else {
            print("AppleScript executed successfully: \(result?.stringValue ?? "No result")")
        }
    }
}
