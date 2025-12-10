//
//  Adventure.swift
//  Mochi
//
//  冒险系统数据模型
//

import Foundation

// MARK: - 冒险物品
struct AdventureItem: Codable, Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let rarity: ItemRarity
    let category: ItemCategory
    
    enum ItemRarity: String, Codable {
        case common = "普通"
        case rare = "稀有"
        case epic = "史诗"
        case legendary = "传说"
        
        var color: String {
            switch self {
            case .common: return "#9E9E9E"      // 灰色
            case .rare: return "#4CAF50"        // 绿色
            case .epic: return "#9C27B0"       // 紫色
            case .legendary: return "#FF9800"  // 橙色
            }
        }
    }
    
    enum ItemCategory: String, Codable {
        case food = "食物"
        case toy = "玩具"
        case decoration = "装饰"
        case special = "特殊"
    }
}

// MARK: - 冒险场景
struct AdventureScene: Codable, Identifiable {
    let id: String
    let name: String
    let emoji: String
    let description: String
    let duration: TimeInterval  // 冒险时长（秒）
    let energyCost: Int         // 消耗能量
    let possibleItems: [String] // 可能获得的物品ID
    let unlockLevel: Int        // 解锁等级（基于冒险次数）
    
    var isUnlocked: Bool {
        // 根据总冒险次数判断是否解锁
        let totalAdventures = AdventureManager.shared.totalAdventures
        return totalAdventures >= unlockLevel
    }
}

// MARK: - 冒险记录
struct AdventureRecord: Codable {
    let sceneId: String
    let startTime: Date
    let endTime: Date?
    let itemsFound: [String]  // 获得的物品ID
    let isCompleted: Bool
}

// MARK: - 冒险管理器
class AdventureManager {
    static let shared = AdventureManager()
    
    private let userDefaults = UserDefaults.standard
    private let itemsKey = "adventureItems"
    private let recordsKey = "adventureRecords"
    private let totalAdventuresKey = "totalAdventures"
    
    // 收集的物品
    var collectedItems: [AdventureItem] = []
    
    // 冒险记录
    var adventureRecords: [AdventureRecord] = []
    
    // 总冒险次数
    var totalAdventures: Int {
        get {
            return userDefaults.integer(forKey: totalAdventuresKey)
        }
        set {
            userDefaults.set(newValue, forKey: totalAdventuresKey)
        }
    }
    
    // 当前进行中的冒险
    var currentAdventure: AdventureRecord?
    
    private init() {
        loadData()
        initializeItems()
    }
    
    // MARK: - 初始化物品库
    private func initializeItems() {
        if collectedItems.isEmpty {
            // 预定义物品库
            let allItems = [
                AdventureItem(id: "fish_1", name: "小鱼干", emoji: "🐟", description: "新鲜的小鱼干，猫咪的最爱", rarity: .common, category: .food),
                AdventureItem(id: "cookie_1", name: "小饼干", emoji: "🍪", description: "香脆的小饼干", rarity: .common, category: .food),
                AdventureItem(id: "ball_1", name: "小皮球", emoji: "⚽", description: "可以滚动的小球", rarity: .rare, category: .toy),
                AdventureItem(id: "ribbon_1", name: "蝴蝶结", emoji: "🎀", description: "漂亮的蝴蝶结装饰", rarity: .rare, category: .decoration),
                AdventureItem(id: "star_1", name: "星星碎片", emoji: "⭐", description: "闪闪发光的星星碎片", rarity: .epic, category: .special),
                AdventureItem(id: "crown_1", name: "小皇冠", emoji: "👑", description: "精致的迷你皇冠", rarity: .epic, category: .decoration),
                AdventureItem(id: "gem_1", name: "神秘宝石", emoji: "💎", description: "传说中的神秘宝石", rarity: .legendary, category: .special),
                AdventureItem(id: "bone_1", name: "大骨头", emoji: "🦴", description: "香喷喷的大骨头", rarity: .common, category: .food),
                AdventureItem(id: "feather_1", name: "彩色羽毛", emoji: "🪶", description: "美丽的彩色羽毛", rarity: .rare, category: .decoration),
                AdventureItem(id: "shell_1", name: "贝壳", emoji: "🐚", description: "海边捡到的贝壳", rarity: .common, category: .decoration)
            ]
            
            // 保存到UserDefaults（作为物品库，不是已收集的物品）
            if let encoded = try? JSONEncoder().encode(allItems) {
                userDefaults.set(encoded, forKey: "adventureItemsLibrary")
            }
        }
    }
    
    // MARK: - 数据持久化
    func saveData() {
        if let encoded = try? JSONEncoder().encode(collectedItems) {
            userDefaults.set(encoded, forKey: itemsKey)
        }
        if let encoded = try? JSONEncoder().encode(adventureRecords) {
            userDefaults.set(encoded, forKey: recordsKey)
        }
        print("✅ 冒险数据已保存")
    }
    
    private func loadData() {
        if let itemsData = userDefaults.data(forKey: itemsKey),
           let decoded = try? JSONDecoder().decode([AdventureItem].self, from: itemsData) {
            collectedItems = decoded
        }
        
        if let recordsData = userDefaults.data(forKey: recordsKey),
           let decoded = try? JSONDecoder().decode([AdventureRecord].self, from: recordsData) {
            adventureRecords = decoded
        }
    }
    
    // MARK: - 冒险场景
    func getAvailableScenes() -> [AdventureScene] {
        return [
            AdventureScene(
                id: "garden",
                name: "花园探险",
                emoji: "🌺",
                description: "在美丽的花园中寻找宝藏",
                duration: 30,
                energyCost: 20,
                possibleItems: ["fish_1", "cookie_1", "ribbon_1", "feather_1"],
                unlockLevel: 0
            ),
            AdventureScene(
                id: "beach",
                name: "海滩寻宝",
                emoji: "🏖️",
                description: "在海边寻找美丽的贝壳",
                duration: 45,
                energyCost: 30,
                possibleItems: ["shell_1", "star_1", "ball_1"],
                unlockLevel: 3
            ),
            AdventureScene(
                id: "forest",
                name: "森林探索",
                emoji: "🌲",
                description: "深入神秘的森林",
                duration: 60,
                energyCost: 40,
                possibleItems: ["gem_1", "crown_1", "star_1"],
                unlockLevel: 5
            )
        ]
    }
    
    // MARK: - 开始冒险
    func startAdventure(scene: AdventureScene) -> Bool {
        // 检查能量是否足够
        let pet = PetManager.shared.currentPet
        if pet.energy < scene.energyCost {
            return false
        }
        
        // 消耗能量
        pet.energy = max(0, pet.energy - scene.energyCost)
        PetManager.shared.savePetState()
        
        // 创建冒险记录
        let record = AdventureRecord(
            sceneId: scene.id,
            startTime: Date(),
            endTime: nil,
            itemsFound: [],
            isCompleted: false
        )
        
        currentAdventure = record
        return true
    }
    
    // MARK: - 完成冒险
    func completeAdventure() -> [AdventureItem] {
        guard var adventure = currentAdventure else {
            return []
        }
        
        // 获取场景信息
        let scenes = getAvailableScenes()
        guard let scene = scenes.first(where: { $0.id == adventure.sceneId }) else {
            return []
        }
        
        // 随机获得物品（1-3个）
        let itemCount = Int.random(in: 1...3)
        var foundItems: [AdventureItem] = []
        
        // 加载物品库
        var allItems: [AdventureItem] = []
        if let itemsData = userDefaults.data(forKey: "adventureItemsLibrary"),
           let decoded = try? JSONDecoder().decode([AdventureItem].self, from: itemsData) {
            allItems = decoded
        }
        
        // 从可能的物品中随机选择
        let availableItems = allItems.filter { scene.possibleItems.contains($0.id) }
        
        for _ in 0..<itemCount {
            if let randomItem = availableItems.randomElement() {
                // 检查是否已收集
                if !collectedItems.contains(where: { $0.id == randomItem.id }) {
                    collectedItems.append(randomItem)
                    foundItems.append(randomItem)
                }
            }
        }
        
        // 更新冒险记录
        adventure = AdventureRecord(
            sceneId: adventure.sceneId,
            startTime: adventure.startTime,
            endTime: Date(),
            itemsFound: foundItems.map { $0.id },
            isCompleted: true
        )
        
        adventureRecords.append(adventure)
        totalAdventures += 1
        
        // 提升宠物快乐度
        let pet = PetManager.shared.currentPet
        pet.happiness = min(100, pet.happiness + 10)
        pet.totalInteractions += 1
        PetManager.shared.savePetState()
        
        // 保存数据
        saveData()
        currentAdventure = nil
        
        return foundItems
    }
    
    // MARK: - 取消冒险
    func cancelAdventure() {
        currentAdventure = nil
    }
}



