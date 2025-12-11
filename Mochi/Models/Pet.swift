//
//  Pet.swift
//  Mochi
//
//  Created by 张弦 on 2025/11/4.
//

import Foundation
import UIKit

// MARK: - 宠物类型
enum PetType: String, Codable {
    case cat = "猫咪"
    case dog = "狗狗"
}

// MARK: - 宠物情绪（2.0版本：新增好奇情绪）
enum PetMood: String, Codable {
    case happy = "开心"
    case normal = "平静"
    case sleepy = "困倦"
    case excited = "兴奋"
    case sad = "低落"
    case curious = "好奇"  // 2.0新增
    
    var emoji: String {
        switch self {
        case .happy: return "😊"
        case .normal: return "😌"
        case .sleepy: return "😴"
        case .excited: return "🤩"
        case .sad: return "🥺"
        case .curious: return "🤔"  // 2.0新增
        }
    }
}

// MARK: - 宠物状态
enum PetState: String, Codable {
    case idle = "待机"
    case playing = "玩耍"
    case sleeping = "睡觉"
    case eating = "进食"
}

// MARK: - 宠物外观类型（2.0版本）
enum PetBodyColor: String, Codable {
    case orange = "橙色"
    case gray = "灰色"
    case white = "白色"
    case black = "黑色"
    case brown = "棕色"
    case calico = "三花"
    
    var hexColor: String {
        switch self {
        case .orange: return "#FFA500"
        case .gray: return "#808080"
        case .white: return "#FFFFFF"
        case .black: return "#000000"
        case .brown: return "#8B4513"
        case .calico: return "#FFD700"
        }
    }
}

enum PetEarType: String, Codable {
    case normal = "普通"
    case pointy = "尖尖"
    case round = "圆圆"
    case floppy = "垂垂"
    
    var emoji: String {
        switch self {
        case .normal: return "👂"
        case .pointy: return "🔺"
        case .round: return "⭕"
        case .floppy: return "📂"
        }
    }
}

// MARK: - 宠物数据模型
class Pet: Codable {
    var name: String
    var type: PetType
    var mood: PetMood
    var state: PetState
    var energy: Int // 0-100（能量值）
    var happiness: Int // 0-100（快乐度）
    var hunger: Int // 0-100（饥饿值，100=饱，0=饿）
    var lastInteractionDate: Date
    var lastFeedTime: Date
    var createdDate: Date
    var totalInteractions: Int
    var adventureItems: [String] // 冒险收集物
    
    // MARK: - 外观属性（2.0版本）
    var bodyColor: PetBodyColor
    var earType: PetEarType
    
    // MARK: - 初始化
    init(name: String = "Mochi", type: PetType = .cat) {
        self.name = name
        self.type = type
        self.mood = .normal
        self.state = .idle
        self.energy = 80
        self.happiness = 70
        self.hunger = 60  // 初始饥饿度
        self.lastInteractionDate = Date()
        self.lastFeedTime = Date()
        self.createdDate = Date()
        self.totalInteractions = 0
        self.adventureItems = []
        
        // 默认外观
        self.bodyColor = .orange
        self.earType = .normal
    }
    
    // MARK: - 交互方法
    
    /// 摸摸宠物
    func pet() {
        happiness = min(100, happiness + 5)
        energy = max(0, energy - 2)
        totalInteractions += 1
        lastInteractionDate = Date()
        updateMood()
    }
    
    /// 喂食
    func feed() {
        happiness = min(100, happiness + 10)
        energy = min(100, energy + 15)
        hunger = min(100, hunger + 30)  // 降低饥饿感
        totalInteractions += 1
        lastInteractionDate = Date()
        lastFeedTime = Date()
        state = .eating
        updateMood()
    }
    
    /// 玩耍
    func play() {
        happiness = min(100, happiness + 15)
        energy = max(0, energy - 10)
        totalInteractions += 1
        lastInteractionDate = Date()
        state = .playing
        updateMood()
    }
    
    /// 睡觉
    func sleep() {
        energy = min(100, energy + 30)
        happiness = min(100, happiness + 5)
        state = .sleeping
        mood = .sleepy
        lastInteractionDate = Date()
    }
    
    /// 唤醒
    func wakeUp() {
        state = .idle
        updateMood()
    }
    
    // MARK: - 私有方法
    
    /// 更新情绪状态
    private func updateMood() {
        if happiness >= 80 && energy >= 60 {
            mood = .excited
        } else if happiness >= 60 {
            mood = .happy
        } else if energy < 30 {
            mood = .sleepy
        } else if happiness < 40 {
            mood = .sad
        } else {
            mood = .normal
        }
    }
    
    /// 随时间自然衰减
    func naturalDecay() {
        let hoursSinceLastInteraction = Date().timeIntervalSince(lastInteractionDate) / 3600
        
        if hoursSinceLastInteraction > 1 {
            // 每小时减少能量、快乐度和饥饿度
            energy = max(0, energy - Int(hoursSinceLastInteraction * 2))
            happiness = max(0, happiness - Int(hoursSinceLastInteraction))
            hunger = max(0, hunger - Int(hoursSinceLastInteraction * 3))  // 饥饿值下降更快
            updateMood()
        }
    }
    
    // MARK: - 计算属性
    
    /// 获取宠物的整体健康度
    var healthScore: Int {
        return (energy + happiness) / 2
    }
    
    /// 判断是否需要关注
    var needsAttention: Bool {
        return happiness < 40 || energy < 30
    }
}

// MARK: - 宠物管理器
class PetManager {
    static let shared = PetManager()
    
    private let userDefaults = UserDefaults.standard
    private let petKey = "savedPet"
    
    var currentPet: Pet
    
    private init() {
        // 尝试加载已保存的宠物
        if let savedData = userDefaults.data(forKey: petKey),
           let decodedPet = try? JSONDecoder().decode(Pet.self, from: savedData) {
            self.currentPet = decodedPet
            // 应用自然衰减
            self.currentPet.naturalDecay()
        } else {
            // 创建新宠物
            self.currentPet = Pet()
        }
    }
    
    /// 保存宠物状态
    func savePetState() {
        if let encoded = try? JSONEncoder().encode(currentPet) {
            userDefaults.set(encoded, forKey: petKey)
            print("✅ 宠物状态已保存")
        }
    }
    
    /// 重置宠物
    func resetPet(type: PetType = .cat) {
        currentPet = Pet(type: type)
        savePetState()
    }
}

