import Cocoa
import CoreGraphics

class MouseEventMonitor: ObservableObject {
    static let shared = MouseEventMonitor()
    
    var isEnabled = true
    private(set) var isRunning = false
    
    private var cgEventTap: CFMachPort?
    private var gestureRecognizer: GestureRecognizer
    
    private init() {
        self.gestureRecognizer = GestureRecognizer()
    }
    
    func startMonitoring() {
        guard !isRunning else {
            print("Monitor is already running.")
            return
        }
        
        print("Starting monitoring...")
        
        let trusted = AXIsProcessTrusted()
        print("Accessibility permission status: \(trusted)")
        
        if !trusted {
            print("⚠️ Accessibility permission required!")
            print("Go to: System Preferences > Security & Privacy > Privacy > Accessibility")
            print("Add this app and enable it.")
            return
        }
        
        if startCGEventTap() {
            isRunning = true
            print("✅ CGEvent tap started successfully. Monitor is now running.")
        } else {
            print("❌ Failed to start CGEvent tap")
        }
    }
    
    private func startCGEventTap() -> Bool {
        let eventMask = CGEventMask(1 << CGEventType.otherMouseDown.rawValue) |
                       CGEventMask(1 << CGEventType.otherMouseUp.rawValue) |
                       CGEventMask(1 << CGEventType.otherMouseDragged.rawValue) |
                       CGEventMask(1 << CGEventType.scrollWheel.rawValue)
        
        let callback: CGEventTapCallBack = { proxy, type, event, refcon in
            // Handle event tap interruptions.
            if [.tapDisabledByTimeout, .tapDisabledByUserInput].contains(type) {
                print("Event tap was disabled, re-enabling.")
                if let tap = MouseEventMonitor.shared.cgEventTap {
                    CGEvent.tapEnable(tap: tap, enable: true)
                }
                return Unmanaged.passUnretained(event)
            }

            guard let refcon = refcon else {
                return Unmanaged.passUnretained(event)
            }
            let monitor = Unmanaged<MouseEventMonitor>.fromOpaque(refcon).takeUnretainedValue()

            DispatchQueue.main.async {
                guard monitor.isEnabled else { return }
                guard let nsEvent = NSEvent(cgEvent: event) else { return }

                switch type {
                case .scrollWheel:
                    let scrollDeltaY = event.getDoubleValueField(.scrollWheelEventDeltaAxis1)
                    if monitor.gestureRecognizer.isMiddleButtonPressed() {
                        monitor.gestureRecognizer.processScrollEvent(scrollDeltaY: scrollDeltaY)
                    }

                case .otherMouseDown, .otherMouseUp, .otherMouseDragged:
                    if nsEvent.buttonNumber == 2 {
                        monitor.gestureRecognizer.processMouseEvent(nsEvent)
                    }

                default:
                    break
                }
            }

            return Unmanaged.passUnretained(event)
        }
        
        let selfPtr = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        
        cgEventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: eventMask,
            callback: callback,
            userInfo: selfPtr
        )
        
        guard let cgEventTap = cgEventTap else {
            print("❌ CGEvent.tapCreate returned nil")
            return false
        }
        
        let runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, cgEventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: cgEventTap, enable: true)
        
        return true
    }
    
    func stopMonitoring() {
        guard isRunning, let cgTap = cgEventTap else {
            return
        }
        
        CGEvent.tapEnable(tap: cgTap, enable: false)
        CFMachPortInvalidate(cgTap)
        cgEventTap = nil
        isRunning = false
        
        print("CGEvent monitoring stopped")
    }
    
    deinit {
        stopMonitoring()
    }
}
