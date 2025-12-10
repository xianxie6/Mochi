//
//  HapticManager.swift
//  Mochi
//
//  Created by 张弦 on 2025/11/4.
//

import UIKit
import CoreHaptics

// MARK: - 触觉反馈类型
enum HapticType {
    case soft       // 轻柔的触感（抚摸）
    case medium     // 中等触感（点击）
    case strong     // 强烈触感（兴奋）
    case heartbeat  // 心跳感（睡眠模式）
    case purr       // 呼噜声触感（猫咪）
    case wagTail    // 摇尾巴触感（狗狗）
}

class HapticManager {
    static let shared = HapticManager()
    
    private var engine: CHHapticEngine?
    private var supportsHaptics: Bool = false
    
    private init() {
        setupHapticEngine()
    }
    
    // MARK: - 初始化触觉引擎
    private func setupHapticEngine() {
        // 检查设备是否支持触觉反馈
        guard CHHapticEngine.capabilitiesForHardware().supportsHaptics else {
            print("⚠️ 设备不支持触觉反馈")
            supportsHaptics = false
            return
        }
        
        supportsHaptics = true
        
        do {
            engine = try CHHapticEngine()
            try engine?.start()
            
            // 引擎重置处理
            engine?.resetHandler = { [weak self] in
                print("🔄 触觉引擎重置")
                do {
                    try self?.engine?.start()
                } catch {
                    print("❌ 触觉引擎重启失败: \(error)")
                }
            }
            
            print("✅ 触觉引擎初始化成功")
        } catch {
            print("❌ 触觉引擎初始化失败: \(error)")
            supportsHaptics = false
        }
    }
    
    // MARK: - 播放触觉反馈
    func playHaptic(_ type: HapticType) {
        guard supportsHaptics, let engine = engine else {
            // 降级为普通震动
            fallbackToBasicHaptic(type)
            return
        }
        
        do {
            let pattern = try createHapticPattern(for: type)
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("❌ 播放触觉反馈失败: \(error)")
            fallbackToBasicHaptic(type)
        }
    }
    
    // MARK: - 创建触觉模式
    private func createHapticPattern(for type: HapticType) throws -> CHHapticPattern {
        var events: [CHHapticEvent] = []
        
        switch type {
        case .soft:
            // 轻柔的单次触感
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.3)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
            let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
            events.append(event)
            
        case .medium:
            // 中等强度触感
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.6)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.5)
            let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
            events.append(event)
            
        case .strong:
            // 强烈触感
            let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 1.0)
            let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.8)
            let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: 0)
            events.append(event)
            
        case .heartbeat:
            // 心跳节奏：两次快速跳动
            for i in 0..<2 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.7)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.3)
                let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: TimeInterval(i) * 0.15)
                events.append(event)
            }
            
        case .purr:
            // 呼噜声：连续的轻微震动
            for i in 0..<5 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.1)
                let event = CHHapticEvent(eventType: .hapticContinuous, parameters: [intensity, sharpness], relativeTime: TimeInterval(i) * 0.2, duration: 0.15)
                events.append(event)
            }
            
        case .wagTail:
            // 摇尾巴：快速的左右摆动感
            for i in 0..<4 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.5)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.4)
                let event = CHHapticEvent(eventType: .hapticTransient, parameters: [intensity, sharpness], relativeTime: TimeInterval(i) * 0.1)
                events.append(event)
            }
        }
        
        return try CHHapticPattern(events: events, parameters: [])
    }
    
    // MARK: - 降级为基础震动
    private func fallbackToBasicHaptic(_ type: HapticType) {
        let generator: UIImpactFeedbackGenerator
        
        switch type {
        case .soft:
            generator = UIImpactFeedbackGenerator(style: .light)
        case .medium, .heartbeat:
            generator = UIImpactFeedbackGenerator(style: .medium)
        case .strong, .purr, .wagTail:
            generator = UIImpactFeedbackGenerator(style: .heavy)
        }
        
        generator.prepare()
        generator.impactOccurred()
    }
    
    // MARK: - 简化的触觉接口
    func playPetHaptic() {
        playHaptic(.soft)
    }
    
    func playFeedHaptic() {
        playHaptic(.medium)
    }
    
    func playPlayHaptic() {
        playHaptic(.strong)
    }
    
    func playSleepHaptic() {
        playHaptic(.heartbeat)
    }
    
    // MARK: - 连续触觉反馈（抚摸时）
    
    /// 播放连续的抚摸触感
    func playContinuousStroke() {
        guard supportsHaptics, let engine = engine else {
            fallbackToBasicHaptic(.soft)
            return
        }
        
        do {
            // 创建连续的柔和触感
            var events: [CHHapticEvent] = []
            for i in 0..<3 {
                let intensity = CHHapticEventParameter(parameterID: .hapticIntensity, value: 0.4)
                let sharpness = CHHapticEventParameter(parameterID: .hapticSharpness, value: 0.2)
                let event = CHHapticEvent(eventType: .hapticContinuous, 
                                        parameters: [intensity, sharpness], 
                                        relativeTime: TimeInterval(i) * 0.15, 
                                        duration: 0.12)
                events.append(event)
            }
            
            let pattern = try CHHapticPattern(events: events, parameters: [])
            let player = try engine.makePlayer(with: pattern)
            try player.start(atTime: 0)
        } catch {
            print("❌ 播放连续触觉失败: \(error)")
            fallbackToBasicHaptic(.soft)
        }
    }
}

