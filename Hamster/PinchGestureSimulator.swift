import Cocoa
import CoreGraphics

class PinchGestureSimulator {
    
    // MARK: - 방법 1: CGEvent를 이용한 핀치 제스처 시뮬레이션
    
    /**
     핀치 제스처 이벤트를 시뮬레이션합니다.
     - parameter magnification: 확대/축소 배율 (양수: 확대, 음수: 축소)
     - parameter location: 제스처가 발생할 위치
     - parameter phase: 제스처의 단계 (.began, .changed, .ended)
     */
    static func simulatePinchGesture(magnification: CGFloat, 
                                   at location: CGPoint, 
                                   phase: NSEvent.Phase = .changed) {
        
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
        CGEventSetType(event, CGEventType(rawValue: 30)!) // NSEventTypeMagnify
        
        // 이벤트 위치 설정
        CGEventSetLocation(event, location)
        
        // 타임스탬프 설정 (현재 시간)
        let timestamp = CGEventTimestamp(mach_absolute_time())
        CGEventSetTimestamp(event, timestamp)
        
        // Magnification 값 설정 (kCGEventFieldMagnificationValue)
        CGEventSetDoubleValueField(event, CGEventField(rawValue: 109)!, Float64(magnification))
        
        // Phase 설정 (kCGEventFieldPhase)
        CGEventSetIntegerValueField(event, CGEventField(rawValue: 132)!, Int64(phase.rawValue))
        
        // 이벤트 전송
        CGEventPost(.cghidEventTap, event)
        
        print("Pinch gesture simulated: magnification=\(magnification), phase=\(phase.rawValue)")
    }
    
    // MARK: - 간단한 확대/축소 메서드
    
    /**
     간단한 확대 제스처
     */
    static func zoomIn(at location: CGPoint, amount: CGFloat = 0.1) {
        simulatePinchGesture(magnification: amount, at: location, phase: .changed)
    }
    
    /**
     간단한 축소 제스처
     */
    static func zoomOut(at location: CGPoint, amount: CGFloat = 0.1) {
        simulatePinchGesture(magnification: -amount, at: location, phase: .changed)
    }
    
    // MARK: - 헬퍼 메서드들
    
    /**
     제스처 시작 이벤트 (NSEventTypeBeginGesture)
     */
    static func simulateGestureBegin(at location: CGPoint) {
        guard let eventSource = CGEventSource(stateID: .hidSystemState),
              let event = CGEvent(source: eventSource) else { return }
        
        CGEventSetType(event, CGEventType(rawValue: 19)!) // NSEventTypeBeginGesture
        CGEventSetLocation(event, location)
        CGEventPost(.cghidEventTap, event)
    }
    
    /**
     제스처 종료 이벤트 (NSEventTypeEndGesture)
     */
    static func simulateGestureEnd(at location: CGPoint) {
        guard let eventSource = CGEventSource(stateID: .hidSystemState),
              let event = CGEvent(source: eventSource) else { return }
        
        CGEventSetType(event, CGEventType(rawValue: 20)!) // NSEventTypeEndGesture
        CGEventSetLocation(event, location)
        CGEventPost(.cghidEventTap, event)
    }
}