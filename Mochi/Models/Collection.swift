//
//  Collection.swift
//  Mochi
//
//  收藏品管理系统 - 2.0版本
//

import Foundation

// MARK: - 收藏品管理器
class CollectionManager {
    static let shared = CollectionManager()
    
    private let userDefaults = UserDefaults.standard
    private let collectionKey = "collectedItems"
    
    // 已收集的物品ID集合
    private var collectedItemIds: Set<String> = []
    
    private init() {
        loadCollection()
    }
    
    // MARK: - 数据持久化
    private func loadCollection() {
        if let data = userDefaults.data(forKey: collectionKey),
           let ids = try? JSONDecoder().decode(Set<String>.self, from: data) {
            collectedItemIds = ids
        }
    }
    
    func saveCollection() {
        if let encoded = try? JSONEncoder().encode(collectedItemIds) {
            userDefaults.set(encoded, forKey: collectionKey)
        }
    }
    
    // MARK: - 收藏品操作
    func addItem(_ itemId: String) {
        collectedItemIds.insert(itemId)
        saveCollection()
    }
    
    func hasItem(_ itemId: String) -> Bool {
        return collectedItemIds.contains(itemId)
    }
    
    func getAllCollectedItems() -> [String] {
        return Array(collectedItemIds)
    }
    
    func getCollectionCount() -> Int {
        return collectedItemIds.count
    }
    
    // MARK: - 获取收藏品详情
    func getCollectedItemsDetails() -> [AdventureItem] {
        let allItems = AdventureManager.shared.getAllItems()
        return allItems.filter { collectedItemIds.contains($0.id) }
    }
    
    // MARK: - 添加物品（从冒险中获得）
    func addItemFromAdventure(_ item: AdventureItem) {
        if !collectedItemIds.contains(item.id) {
            collectedItemIds.insert(item.id)
            saveCollection()
        }
    }
}

