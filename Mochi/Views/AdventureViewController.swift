//
//  AdventureViewController.swift
//  Mochi
//
//  冒险模块 - 探索场景，收集物品
//

import UIKit
import ObjectiveC

class AdventureViewController: UIViewController {
    
    // MARK: - UI Components
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    
    // 标题区域
    private let titleLabel = UILabel()
    private let subtitleLabel = UILabel()
    
    // 当前冒险状态
    private let statusCard = UIView()
    private let statusLabel = UILabel()
    private let energyLabel = UILabel()
    
    // 场景选择区域
    private let scenesStackView = UIStackView()
    
    // 收集物品展示
    private let collectionLabel = UILabel()
    private let collectionScrollView = UIScrollView()
    private let collectionStackView = UIStackView()
    
    // 开始/继续冒险按钮
    private let adventureButton = UIButton(type: .system)
    
    // MARK: - Properties
    private let adventureManager = AdventureManager.shared
    private let petManager = PetManager.shared
    private var selectedScene: AdventureScene?
    private var adventureTimer: Timer?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        updateUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUI()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        adventureTimer?.invalidate()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = Colors.mintGreen
        
        // 导航栏
        navigationItem.title = "冒险"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .close,
            target: self,
            action: #selector(closeButtonTapped)
        )
        
        // ScrollView
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)
        
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // 标题
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "🌟 开始冒险"
        titleLabel.font = Fonts.title
        titleLabel.textColor = Colors.deepTeal
        titleLabel.textAlignment = .center
        contentView.addSubview(titleLabel)
        
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        subtitleLabel.text = "探索不同场景，收集稀有物品"
        subtitleLabel.font = Fonts.caption
        subtitleLabel.textColor = Colors.neutralGray
        subtitleLabel.textAlignment = .center
        subtitleLabel.numberOfLines = 0
        contentView.addSubview(subtitleLabel)
        
        // 状态卡片
        setupStatusCard()
        
        // 场景选择
        setupScenesView()
        
        // 收集物品
        setupCollectionView()
        
        // 冒险按钮
        setupAdventureButton()
    }
    
    private func setupStatusCard() {
        statusCard.translatesAutoresizingMaskIntoConstraints = false
        statusCard.backgroundColor = Colors.pureWhite
        statusCard.layer.cornerRadius = Layout.cornerRadiusMedium
        statusCard.addSoftShadow()
        contentView.addSubview(statusCard)
        
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.font = Fonts.body
        statusLabel.textColor = Colors.deepTeal
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0
        statusCard.addSubview(statusLabel)
        
        energyLabel.translatesAutoresizingMaskIntoConstraints = false
        energyLabel.font = Fonts.caption
        energyLabel.textColor = Colors.neutralGray
        energyLabel.textAlignment = .center
        statusCard.addSubview(energyLabel)
    }
    
    private func setupScenesView() {
        let scenesTitleLabel = UILabel()
        scenesTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        scenesTitleLabel.text = "🗺️ 选择冒险场景"
        scenesTitleLabel.font = Fonts.body
        scenesTitleLabel.textColor = Colors.deepTeal
        contentView.addSubview(scenesTitleLabel)
        
        scenesStackView.translatesAutoresizingMaskIntoConstraints = false
        scenesStackView.axis = .vertical
        scenesStackView.spacing = Layout.spacingMedium
        scenesStackView.distribution = .fillEqually
        contentView.addSubview(scenesStackView)
        
        NSLayoutConstraint.activate([
            scenesTitleLabel.topAnchor.constraint(equalTo: statusCard.bottomAnchor, constant: Layout.spacingLarge),
            scenesTitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            scenesTitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            
            scenesStackView.topAnchor.constraint(equalTo: scenesTitleLabel.bottomAnchor, constant: Layout.spacingMedium),
            scenesStackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            scenesStackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium)
        ])
    }
    
    private func setupCollectionView() {
        collectionLabel.translatesAutoresizingMaskIntoConstraints = false
        collectionLabel.text = "📦 收集的物品"
        collectionLabel.font = Fonts.body
        collectionLabel.textColor = Colors.deepTeal
        contentView.addSubview(collectionLabel)
        
        collectionScrollView.translatesAutoresizingMaskIntoConstraints = false
        collectionScrollView.showsHorizontalScrollIndicator = false
        contentView.addSubview(collectionScrollView)
        
        collectionStackView.translatesAutoresizingMaskIntoConstraints = false
        collectionStackView.axis = .horizontal
        collectionStackView.spacing = Layout.spacingMedium
        collectionScrollView.addSubview(collectionStackView)
    }
    
    private func setupAdventureButton() {
        adventureButton.translatesAutoresizingMaskIntoConstraints = false
        adventureButton.backgroundColor = Colors.softPurple
        adventureButton.setTitleColor(.white, for: .normal)
        adventureButton.titleLabel?.font = Fonts.body
        adventureButton.layer.cornerRadius = Layout.cornerRadiusMedium
        adventureButton.addTarget(self, action: #selector(adventureButtonTapped), for: .touchUpInside)
        contentView.addSubview(adventureButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // ScrollView
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // ContentView
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // 标题
            titleLabel.topAnchor.constraint(equalTo: contentView.topAnchor, constant: Layout.spacingLarge),
            titleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            titleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: Layout.spacingSmall),
            subtitleLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            subtitleLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            
            // 状态卡片
            statusCard.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: Layout.spacingLarge),
            statusCard.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            statusCard.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            statusCard.heightAnchor.constraint(equalToConstant: 100),
            
            statusLabel.topAnchor.constraint(equalTo: statusCard.topAnchor, constant: Layout.spacingMedium),
            statusLabel.leadingAnchor.constraint(equalTo: statusCard.leadingAnchor, constant: Layout.spacingMedium),
            statusLabel.trailingAnchor.constraint(equalTo: statusCard.trailingAnchor, constant: -Layout.spacingMedium),
            
            energyLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: Layout.spacingSmall),
            energyLabel.leadingAnchor.constraint(equalTo: statusCard.leadingAnchor, constant: Layout.spacingMedium),
            energyLabel.trailingAnchor.constraint(equalTo: statusCard.trailingAnchor, constant: -Layout.spacingMedium),
            energyLabel.bottomAnchor.constraint(lessThanOrEqualTo: statusCard.bottomAnchor, constant: -Layout.spacingMedium),
            
            // 收集物品
            collectionLabel.topAnchor.constraint(equalTo: scenesStackView.bottomAnchor, constant: Layout.spacingLarge),
            collectionLabel.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            collectionLabel.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            
            collectionScrollView.topAnchor.constraint(equalTo: collectionLabel.bottomAnchor, constant: Layout.spacingMedium),
            collectionScrollView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            collectionScrollView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            collectionScrollView.heightAnchor.constraint(equalToConstant: 120),
            
            collectionStackView.topAnchor.constraint(equalTo: collectionScrollView.topAnchor),
            collectionStackView.leadingAnchor.constraint(equalTo: collectionScrollView.leadingAnchor, constant: Layout.spacingMedium),
            collectionStackView.trailingAnchor.constraint(equalTo: collectionScrollView.trailingAnchor, constant: -Layout.spacingMedium),
            collectionStackView.bottomAnchor.constraint(equalTo: collectionScrollView.bottomAnchor),
            collectionStackView.heightAnchor.constraint(equalTo: collectionScrollView.heightAnchor),
            
            // 冒险按钮
            adventureButton.topAnchor.constraint(equalTo: collectionScrollView.bottomAnchor, constant: Layout.spacingLarge),
            adventureButton.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: Layout.spacingMedium),
            adventureButton.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -Layout.spacingMedium),
            adventureButton.heightAnchor.constraint(equalToConstant: 56),
            adventureButton.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -Layout.spacingLarge)
        ])
    }
    
    // MARK: - Update UI
    private func updateUI() {
        updateStatusCard()
        updateScenes()
        updateCollection()
        updateAdventureButton()
    }
    
    private func updateStatusCard() {
        let pet = petManager.currentPet
        
        if let adventure = adventureManager.currentAdventure {
            // 正在冒险中
            let elapsed = Date().timeIntervalSince(adventure.startTime)
            let scenes = adventureManager.getAvailableScenes()
            if let scene = scenes.first(where: { $0.id == adventure.sceneId }) {
                let remaining = max(0, scene.duration - elapsed)
                let minutes = Int(remaining) / 60
                let seconds = Int(remaining) % 60
                statusLabel.text = "⏳ 正在冒险中...\n剩余时间: \(minutes)分\(seconds)秒"
            }
        } else {
            statusLabel.text = "✨ 准备开始新的冒险"
        }
        
        energyLabel.text = "⚡️ 当前能量: \(pet.energy)%"
    }
    
    private func updateScenes() {
        // 清除现有场景
        scenesStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let scenes = adventureManager.getAvailableScenes()
        
        for scene in scenes {
            let sceneCard = createSceneCard(scene: scene)
            scenesStackView.addArrangedSubview(sceneCard)
        }
    }
    
    private func createSceneCard(scene: AdventureScene) -> UIView {
        let card = UIView()
        card.translatesAutoresizingMaskIntoConstraints = false
        card.backgroundColor = Colors.pureWhite
        card.layer.cornerRadius = Layout.cornerRadiusMedium
        card.addSoftShadow()
        
        // 点击手势
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(sceneCardTapped(_:)))
        card.addGestureRecognizer(tapGesture)
        card.tag = Int(scene.id.hashValue) // 简单标记
        
        // 场景信息
        let emojiLabel = UILabel()
        emojiLabel.text = scene.emoji
        emojiLabel.font = .systemFont(ofSize: 40)
        emojiLabel.textAlignment = .center
        
        let nameLabel = UILabel()
        nameLabel.text = scene.name
        nameLabel.font = Fonts.body
        nameLabel.textColor = Colors.deepTeal
        nameLabel.textAlignment = .center
        
        let descLabel = UILabel()
        descLabel.text = scene.description
        descLabel.font = Fonts.caption
        descLabel.textColor = Colors.neutralGray
        descLabel.textAlignment = .center
        descLabel.numberOfLines = 0
        
        let costLabel = UILabel()
        costLabel.text = "消耗能量: \(scene.energyCost)"
        costLabel.font = Fonts.caption
        costLabel.textColor = Colors.energyYellow
        costLabel.textAlignment = .center
        
        let lockLabel = UILabel()
        lockLabel.text = scene.isUnlocked ? "" : "🔒 需要 \(scene.unlockLevel) 次冒险解锁"
        lockLabel.font = Fonts.caption
        lockLabel.textColor = Colors.neutralGray
        lockLabel.textAlignment = .center
        
        [emojiLabel, nameLabel, descLabel, costLabel, lockLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            card.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            card.heightAnchor.constraint(equalToConstant: 140),
            
            emojiLabel.topAnchor.constraint(equalTo: card.topAnchor, constant: Layout.spacingSmall),
            emojiLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Layout.spacingSmall),
            nameLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Layout.spacingSmall),
            
            descLabel.topAnchor.constraint(equalTo: nameLabel.bottomAnchor, constant: 4),
            descLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Layout.spacingSmall),
            descLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Layout.spacingSmall),
            
            costLabel.topAnchor.constraint(equalTo: descLabel.bottomAnchor, constant: 4),
            costLabel.centerXAnchor.constraint(equalTo: card.centerXAnchor),
            
            lockLabel.topAnchor.constraint(equalTo: costLabel.bottomAnchor, constant: 4),
            lockLabel.leadingAnchor.constraint(equalTo: card.leadingAnchor, constant: Layout.spacingSmall),
            lockLabel.trailingAnchor.constraint(equalTo: card.trailingAnchor, constant: -Layout.spacingSmall),
            lockLabel.bottomAnchor.constraint(lessThanOrEqualTo: card.bottomAnchor, constant: -Layout.spacingSmall)
        ])
        
        // 存储场景信息
        objc_setAssociatedObject(card, "scene", scene, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        
        // 如果未解锁，降低透明度
        if !scene.isUnlocked {
            card.alpha = 0.6
        }
        
        return card
    }
    
    private func updateCollection() {
        // 清除现有物品
        collectionStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        let items = adventureManager.collectedItems
        
        if items.isEmpty {
            let emptyLabel = UILabel()
            emptyLabel.text = "还没有收集到物品，快去冒险吧！"
            emptyLabel.font = Fonts.caption
            emptyLabel.textColor = Colors.neutralGray
            emptyLabel.textAlignment = .center
            collectionStackView.addArrangedSubview(emptyLabel)
        } else {
            for item in items {
                let itemView = createItemView(item: item)
                collectionStackView.addArrangedSubview(itemView)
            }
        }
    }
    
    private func createItemView(item: AdventureItem) -> UIView {
        let container = UIView()
        container.translatesAutoresizingMaskIntoConstraints = false
        container.backgroundColor = Colors.pureWhite
        container.layer.cornerRadius = Layout.cornerRadiusSmall
        container.addSoftShadow()
        
        let emojiLabel = UILabel()
        emojiLabel.text = item.emoji
        emojiLabel.font = .systemFont(ofSize: 40)
        emojiLabel.textAlignment = .center
        
        let nameLabel = UILabel()
        nameLabel.text = item.name
        nameLabel.font = Fonts.caption
        nameLabel.textColor = Colors.deepTeal
        nameLabel.textAlignment = .center
        nameLabel.numberOfLines = 2
        
        [emojiLabel, nameLabel].forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            container.addSubview($0)
        }
        
        NSLayoutConstraint.activate([
            container.widthAnchor.constraint(equalToConstant: 100),
            container.heightAnchor.constraint(equalToConstant: 100),
            
            emojiLabel.topAnchor.constraint(equalTo: container.topAnchor, constant: 8),
            emojiLabel.centerXAnchor.constraint(equalTo: container.centerXAnchor),
            
            nameLabel.topAnchor.constraint(equalTo: emojiLabel.bottomAnchor, constant: 4),
            nameLabel.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 4),
            nameLabel.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -4),
            nameLabel.bottomAnchor.constraint(lessThanOrEqualTo: container.bottomAnchor, constant: -8)
        ])
        
        return container
    }
    
    private func updateAdventureButton() {
        if let adventure = adventureManager.currentAdventure {
            adventureButton.setTitle("⏳ 冒险进行中...", for: .normal)
            adventureButton.isEnabled = false
            adventureButton.alpha = 0.6
            
            // 启动定时器更新倒计时
            startAdventureTimer()
        } else if selectedScene != nil {
            adventureButton.setTitle("🚀 开始冒险", for: .normal)
            adventureButton.isEnabled = true
            adventureButton.alpha = 1.0
        } else {
            adventureButton.setTitle("请选择冒险场景", for: .normal)
            adventureButton.isEnabled = false
            adventureButton.alpha = 0.6
        }
    }
    
    private func startAdventureTimer() {
        adventureTimer?.invalidate()
        adventureTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateStatusCard()
            
            // 检查冒险是否完成
            if let adventure = self?.adventureManager.currentAdventure {
                let scenes = self?.adventureManager.getAvailableScenes() ?? []
                if let scene = scenes.first(where: { $0.id == adventure.sceneId }) {
                    let elapsed = Date().timeIntervalSince(adventure.startTime)
                    if elapsed >= scene.duration {
                        self?.completeAdventure()
                    }
                }
            }
        }
    }
    
    // MARK: - Actions
    @objc private func closeButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc private func sceneCardTapped(_ gesture: UITapGestureRecognizer) {
        guard let card = gesture.view,
              let scene = objc_getAssociatedObject(card, "scene") as? AdventureScene else {
            return
        }
        
        if !scene.isUnlocked {
            showAlert(title: "场景未解锁", message: "需要完成 \(scene.unlockLevel) 次冒险才能解锁此场景")
            return
        }
        
        // 取消之前的选择
        scenesStackView.arrangedSubviews.forEach { view in
            view.layer.borderWidth = 0
        }
        
        // 选中当前场景
        card.layer.borderWidth = 3
        card.layer.borderColor = Colors.softPurple.cgColor
        
        selectedScene = scene
        updateAdventureButton()
        
        // 触觉反馈
        HapticManager.shared.playHaptic(.soft)
    }
    
    @objc private func adventureButtonTapped() {
        guard let scene = selectedScene else {
            return
        }
        
        // 检查能量
        let pet = petManager.currentPet
        if pet.energy < scene.energyCost {
            showAlert(title: "能量不足", message: "需要 \(scene.energyCost) 点能量才能开始冒险")
            return
        }
        
        // 开始冒险
        if adventureManager.startAdventure(scene: scene) {
            showAdventureStartedAlert(scene: scene)
            updateUI()
            
            // 触觉反馈
            HapticManager.shared.playHaptic(.medium)
        }
    }
    
    private func completeAdventure() {
        adventureTimer?.invalidate()
        
        let foundItems = adventureManager.completeAdventure()
        
        if foundItems.isEmpty {
            showAlert(title: "冒险完成", message: "很遗憾，这次没有找到物品。下次再试试吧！")
        } else {
            let itemsText = foundItems.map { "\($0.emoji) \($0.name)" }.joined(separator: "\n")
            showAlert(title: "🎉 冒险完成！", message: "找到了以下物品：\n\n\(itemsText)")
        }
        
        updateUI()
        
        // 触觉反馈
        HapticManager.shared.playHaptic(.strong)
    }
    
    // MARK: - Helper
    private func showAlert(title: String, message: String) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
    
    private func showAdventureStartedAlert(scene: AdventureScene) {
        let minutes = Int(scene.duration) / 60
        let seconds = Int(scene.duration) % 60
        let message = "已开始 \(scene.name)！\n\n预计 \(minutes) 分 \(seconds) 秒后完成。\n\n你可以关闭页面，冒险会在后台进行。"
        
        let alert = UIAlertController(title: "🚀 冒险开始", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "确定", style: .default))
        present(alert, animated: true)
    }
}



