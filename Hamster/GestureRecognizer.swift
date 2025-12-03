import Cocoa

enum GestureState {
    case idle
    case middleButtonPressed(startPoint: NSPoint, startTime: Date)
    case gesturing(startPoint: NSPoint, currentPoint: NSPoint)
    case scrolling
}

enum GestureType {
    case click
    case swipeLeft
    case swipeRight
    case swipeUp
    case swipeDown
}

class GestureRecognizer {
    private var state: GestureState = .idle
    private let minimumGestureDistance: CGFloat = 50.0
    private let maximumClickDuration: TimeInterval = 0.3
    private let systemController = SystemController()
    private var buttonClicked: Bool = false
    func processMouseEvent(_ event: NSEvent) {
        let currentPoint = NSPoint(x: event.locationInWindow.x, y: event.locationInWindow.y)
        let currentTime = Date()
        
        switch event.type {
        case .otherMouseDown:
            if event.buttonNumber == 2 {
                print("Middle Button Clicked!")
                buttonClicked = true
                state = .middleButtonPressed(startPoint: currentPoint, startTime: currentTime)
            }
            
        case .otherMouseDragged:
            if case let .middleButtonPressed(startPoint, _) = state {
                state = .gesturing(startPoint: startPoint, currentPoint: currentPoint)
            } else if case let .gesturing(startPoint, _) = state {
                state = .gesturing(startPoint: startPoint, currentPoint: currentPoint)
            }
            
        case .otherMouseUp:
            if event.buttonNumber == 2 {
                buttonClicked = false
                handleMouseUp(at: currentPoint, time: currentTime)
                print("Middle Button Released!")
                state = .idle
            }
        default:
            break
        }
    }
    
    private func handleMouseUp(at endPoint: NSPoint, time: Date) {
        switch state {
        case .middleButtonPressed(_, let startTime):
            let duration = time.timeIntervalSince(startTime)
            if duration <= maximumClickDuration {
                executeGesture(.click)
            }
            
        case .gesturing(let startPoint, _):
            if let gestureType = recognizeGesture(from: startPoint, to: endPoint) {
                executeGesture(gestureType)
            }
            
        case .scrolling:
            print("Mouse released after scrolling - no action")
            break
            
        case .idle:
            break
        }
    }
    
    private func recognizeGesture(from start: NSPoint, to end: NSPoint) -> GestureType? {
        let deltaX = end.x - start.x
        let deltaY = end.y - start.y
        let distance = sqrt(deltaX * deltaX + deltaY * deltaY)
        
        guard distance >= minimumGestureDistance else {
            return .click
        }
        
        let angle = atan2(deltaY, deltaX) * 180 / .pi
        let normalizedAngle = angle < 0 ? angle + 360 : angle
        
        if normalizedAngle >= 315 || normalizedAngle < 45 {
            return .swipeRight
        } else if normalizedAngle >= 45 && normalizedAngle < 135 {
            return .swipeUp
        } else if normalizedAngle >= 135 && normalizedAngle < 225 {
            return .swipeLeft
        } else {
            return .swipeDown
        }
    }
    
    private func executeGesture(_ gestureType: GestureType) {
        switch gestureType {
        case .click:
            systemController.showMissionControl()
        case .swipeLeft:
            systemController.switchToNextDesktop()
        case .swipeRight:
            systemController.switchToPreviousDesktop()
        case .swipeUp:
            systemController.showLaunchpad()
        case .swipeDown:
            systemController.showDesktop()
        }
        
        print("Executed gesture: \(gestureType)")
    }
    
    func processScrollEvent(scrollDeltaY: Double) {
        if buttonClicked {
            // 스크롤이 발생하면 상태를 scrolling으로 변경
            state = .scrolling
            
            // 현재 마우스 위치 가져오기 (CGEvent 방식)
            let mouseLocation = CGPoint(x: NSEvent.mouseLocation.x, 
                                      y: CGFloat(CGDisplayPixelsHigh(CGMainDisplayID())) - NSEvent.mouseLocation.y)
            
            if scrollDeltaY > 0 {
                print("Middle button + scroll up at (\(mouseLocation.x), \(mouseLocation.y))")
                systemController.zoomIn(at: mouseLocation)
            } else if scrollDeltaY < 0 {
                print("Middle button + scroll down at (\(mouseLocation.x), \(mouseLocation.y))")
                systemController.zoomOut(at: mouseLocation)
            }
        }
    }
    
    
    func isMiddleButtonPressed() -> Bool {
        return buttonClicked
    }
}
