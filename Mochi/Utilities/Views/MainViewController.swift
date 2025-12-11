//
//  MainViewController.swift
//  Mochi
//
//  主界面控制器
//

import UIKit

class MainViewController: UIViewController {
    
    // MARK: - UI Components
    // 宠物形象
    private let petImageView = UIImageView()
    
    // 问候气泡
    private let greetingBubble = UIView()
    private let greetingLabel = UILabel()
    
    // 状态进度条
    private let energyProgressView = UIProgressView(progressViewStyle: .default)
    private let energyLabel = UILabel()
    private let happinessProgressView = UIProgressView(progressViewStyle: .default)
    private let happinessLabel = UILabel()
    
    // 底部交互区域
    private let bottomContainerView = UIView()
    private let instructionLabel = UILabel()
    
    // 交互按钮
    private let petButton = UIButton(type: .system)
    private let feedButton = UIButton(type: .system)
    private let playButton = UIButton(type: .system)
    private let sleepButton = UIButton(type: .system)
    
    // 食物图标
    private let fishButton = UIButton(type: .system)
    private let cookieButton = UIButton(type: .system)
    
    // MARK: - Properties
    private let petManager = PetManager.shared
    private let hapticManager = HapticManager.shared
    private let audioManager = AudioManager.shared
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupNavigationBar()
        updateUI()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        updateUI()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        view.backgroundColor = .white
        
        // 宠物形象
        setupPetImageView()
        
        // 问候气泡
        setupGreetingBubble()
        
        // 状态进度条
        setupStatusBars()
        
        // 底部交互区域
        setupBottomContainer()
        
        // 设置约束
        setupConstraints()
    }
    
    private func setupPetImageView() {
        petImageView.translatesAutoresizingMaskIntoConstraints = false
        petImageView.contentMode = .scaleAspectFit
        view.addSubview(petImageView)
    }
    
    private func setupGreetingBubble() {
        greetingBubble.translatesAutoresizingMaskIntoConstraints = false
        greetingBubble.backgroundColor = .white
        greetingBubble.layer.cornerRadius = 16
        greetingBubble.addSoftShadow()
        view.addSubview(greetingBubble)
        
        greetingLabel.translatesAutoresizingMaskIntoConstraints = false
        greetingLabel.text = "Hi~主人"
        greetingLabel.font = Fonts.title
        greetingLabel.textColor = Colors.deepTeal
        greetingLabel.textAlignment = .center
        greetingBubble.addSubview(greetingLabel)
    }
    
    private func setupStatusBars() {
        // 能量进度条
        energyProgressView.translatesAutoresizingMaskIntoConstraints = false
        energyProgressView.progressTintColor = Colors.energyYellow
        energyProgressView.trackTintColor = Colors.lightGray
        energyProgressView.layer.cornerRadius = 4
        energyProgressView.clipsToBounds = true
        view.addSubview(energyProgressView)
        
        energyLabel.translatesAutoresizingMaskIntoConstraints = false
        energyLabel.text = "⚡ 能量 0%"
        energyLabel.font = Fonts.body
        energyLabel.textColor = Colors.deepTeal
        view.addSubview(energyLabel)
        
        // 快乐度进度条
        happinessProgressView.translatesAutoresizingMaskIntoConstraints = false
        happinessProgressView.progressTintColor = Colors.heartPink
        happinessProgressView.trackTintColor = Colors.lightGray
        happinessProgressView.layer.cornerRadius = 4
        happinessProgressView.clipsToBounds = true
        view.addSubview(happinessProgressView)
        
        happinessLabel.translatesAutoresizingMaskIntoConstraints = false
        happinessLabel.text = "❤️ 快乐 0%"
        happinessLabel.font = Fonts.body
        happinessLabel.textColor = Colors.deepTeal
        view.addSubview(happinessLabel)
    }
    
    private func setupBottomContainer() {
        // 底部容器（紫色渐变背景）
        bottomContainerView.translatesAutoresizingMaskIntoConstraints = false
        bottomContainerView.isUserInteractionEnabled = true
        addGradientToBottomContainer()
        view.addSubview(bottomContainerView)
        
        // 提示文字
        instructionLabel.translatesAutoresizingMaskIntoConstraints = false
        instructionLabel.text = "拖拽食物喂食"
        instructionLabel.font = Fonts.caption
        instructionLabel.textColor = Colors.neutralGray
        instructionLabel.textAlignment = .center
        bottomContainerView.addSubview(instructionLabel)
        
        // 食物按钮
        setupFoodButtons()
        
        // 交互按钮
        setupActionButtons()
    }
    
    private func addGradientToBottomContainer() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0xAD/255.0, green: 0xA4/255.0, blue: 0xF2/255.0, alpha: 1.0).cgColor, // #ADA4F2
            UIColor(red: 0x8F/255.0, green: 0x8F/255.0, blue: 0xFA/255.0, alpha: 1.0).cgColor  // #8F8FFA
        ]
        gradientLayer.startPoint = CGPoint(x: 0, y: 0)
        gradientLayer.endPoint = CGPoint(x: 1, y: 1)
        bottomContainerView.layer.insertSublayer(gradientLayer, at: 0)
        
        // 在 viewDidLayoutSubviews 中更新 frame
        DispatchQueue.main.async {
            gradientLayer.frame = self.bottomContainerView.bounds
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = bottomContainerView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = bottomContainerView.bounds
        }
    }
    
    private func setupFoodButtons() {
        // 鱼
        fishButton.translatesAutoresizingMaskIntoConstraints = false
        fishButton.setTitle("🐟", for: .normal)
        fishButton.titleLabel?.font = .systemFont(ofSize: 32)
        fishButton.backgroundColor = .white
        fishButton.layer.cornerRadius = 30
        fishButton.addSoftShadow()
        fishButton.addTarget(self, action: #selector(fishButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(fishButton)
        
        // 饼干
        cookieButton.translatesAutoresizingMaskIntoConstraints = false
        cookieButton.setTitle("🍪", for: .normal)
        cookieButton.titleLabel?.font = .systemFont(ofSize: 32)
        cookieButton.backgroundColor = .white
        cookieButton.layer.cornerRadius = 30
        cookieButton.addSoftShadow()
        cookieButton.addTarget(self, action: #selector(cookieButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(cookieButton)
    }
    
    private func setupActionButtons() {
        let buttonSize: CGFloat = 60
        let buttonCornerRadius: CGFloat = 30
        
        // 抚摸按钮
        petButton.translatesAutoresizingMaskIntoConstraints = false
        petButton.setTitle("✋", for: .normal)
        petButton.titleLabel?.font = .systemFont(ofSize: 24)
        petButton.backgroundColor = .white
        petButton.layer.cornerRadius = buttonCornerRadius
        petButton.addSoftShadow()
        petButton.addTarget(self, action: #selector(petButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(petButton)
        
        // 投喂按钮
        feedButton.translatesAutoresizingMaskIntoConstraints = false
        feedButton.setTitle("🍴", for: .normal)
        feedButton.titleLabel?.font = .systemFont(ofSize: 24)
        feedButton.backgroundColor = .white
        feedButton.layer.cornerRadius = buttonCornerRadius
        feedButton.addSoftShadow()
        feedButton.addTarget(self, action: #selector(feedButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(feedButton)
        
        // 逗弄按钮
        playButton.translatesAutoresizingMaskIntoConstraints = false
        playButton.setTitle("🎾", for: .normal)
        playButton.titleLabel?.font = .systemFont(ofSize: 24)
        playButton.backgroundColor = .white
        playButton.layer.cornerRadius = buttonCornerRadius
        playButton.addSoftShadow()
        playButton.addTarget(self, action: #selector(playButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(playButton)
        
        // 睡眠按钮
        sleepButton.translatesAutoresizingMaskIntoConstraints = false
        sleepButton.setTitle("🌙", for: .normal)
        sleepButton.titleLabel?.font = .systemFont(ofSize: 24)
        sleepButton.backgroundColor = .white
        sleepButton.layer.cornerRadius = buttonCornerRadius
        sleepButton.addSoftShadow()
        sleepButton.isUserInteractionEnabled = true
        sleepButton.addTarget(self, action: #selector(sleepButtonTapped), for: .touchUpInside)
        bottomContainerView.addSubview(sleepButton)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // 宠物形象（居中偏上）
            petImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            petImageView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 80),
            petImageView.widthAnchor.constraint(equalToConstant: 200),
            petImageView.heightAnchor.constraint(equalToConstant: 200),
            
            // 问候气泡（宠物下方）
            greetingBubble.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            greetingBubble.topAnchor.constraint(equalTo: petImageView.bottomAnchor, constant: 20),
            greetingBubble.widthAnchor.constraint(equalToConstant: 120),
            greetingBubble.heightAnchor.constraint(equalToConstant: 40),
            
            greetingLabel.centerXAnchor.constraint(equalTo: greetingBubble.centerXAnchor),
            greetingLabel.centerYAnchor.constraint(equalTo: greetingBubble.centerYAnchor),
            
            // 能量进度条
            energyLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.spacingLarge),
            energyLabel.topAnchor.constraint(equalTo: greetingBubble.bottomAnchor, constant: Layout.spacingLarge),
            
            energyProgressView.leadingAnchor.constraint(equalTo: energyLabel.trailingAnchor, constant: Layout.spacingMedium),
            energyProgressView.centerYAnchor.constraint(equalTo: energyLabel.centerYAnchor),
            energyProgressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.spacingLarge),
            energyProgressView.heightAnchor.constraint(equalToConstant: 8),
            
            // 快乐度进度条
            happinessLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.spacingLarge),
            happinessLabel.topAnchor.constraint(equalTo: energyLabel.bottomAnchor, constant: Layout.spacingMedium),
            
            happinessProgressView.leadingAnchor.constraint(equalTo: happinessLabel.trailingAnchor, constant: Layout.spacingMedium),
            happinessProgressView.centerYAnchor.constraint(equalTo: happinessLabel.centerYAnchor),
            happinessProgressView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.spacingLarge),
            happinessProgressView.heightAnchor.constraint(equalToConstant: 8),
            
            // 底部容器
            bottomContainerView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            bottomContainerView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            bottomContainerView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            bottomContainerView.heightAnchor.constraint(equalToConstant: 200),
            
            // 提示文字
            instructionLabel.centerXAnchor.constraint(equalTo: bottomContainerView.centerXAnchor),
            instructionLabel.topAnchor.constraint(equalTo: bottomContainerView.topAnchor, constant: Layout.spacingMedium),
            
            // 食物按钮（上方）
            fishButton.leadingAnchor.constraint(equalTo: bottomContainerView.leadingAnchor, constant: Layout.spacingLarge),
            fishButton.topAnchor.constraint(equalTo: instructionLabel.bottomAnchor, constant: Layout.spacingMedium),
            fishButton.widthAnchor.constraint(equalToConstant: 60),
            fishButton.heightAnchor.constraint(equalToConstant: 60),
            
            cookieButton.leadingAnchor.constraint(equalTo: fishButton.trailingAnchor, constant: Layout.spacingMedium),
            cookieButton.topAnchor.constraint(equalTo: fishButton.topAnchor),
            cookieButton.widthAnchor.constraint(equalToConstant: 60),
            cookieButton.heightAnchor.constraint(equalToConstant: 60),
            
            // 交互按钮（下方，水平排列）
            petButton.leadingAnchor.constraint(equalTo: bottomContainerView.leadingAnchor, constant: Layout.spacingLarge),
            petButton.topAnchor.constraint(equalTo: fishButton.bottomAnchor, constant: Layout.spacingMedium),
            petButton.widthAnchor.constraint(equalToConstant: 60),
            petButton.heightAnchor.constraint(equalToConstant: 60),
            
            feedButton.leadingAnchor.constraint(equalTo: petButton.trailingAnchor, constant: Layout.spacingMedium),
            feedButton.topAnchor.constraint(equalTo: petButton.topAnchor),
            feedButton.widthAnchor.constraint(equalToConstant: 60),
            feedButton.heightAnchor.constraint(equalToConstant: 60),
            
            playButton.leadingAnchor.constraint(equalTo: feedButton.trailingAnchor, constant: Layout.spacingMedium),
            playButton.topAnchor.constraint(equalTo: petButton.topAnchor),
            playButton.widthAnchor.constraint(equalToConstant: 60),
            playButton.heightAnchor.constraint(equalToConstant: 60),
            
            sleepButton.leadingAnchor.constraint(equalTo: playButton.trailingAnchor, constant: Layout.spacingMedium),
            sleepButton.topAnchor.constraint(equalTo: petButton.topAnchor),
            sleepButton.widthAnchor.constraint(equalToConstant: 60),
            sleepButton.heightAnchor.constraint(equalToConstant: 60)
        ])
    }
    
    private func setupNavigationBar() {
        // 导航栏标题
        navigationItem.title = "Mochi 🐱"
        
        // 左侧：冒险按钮
        let adventureButton = UIBarButtonItem(
            title: "冒险",
            style: .plain,
            target: self,
            action: #selector(adventureButtonTapped)
        )
        adventureButton.tintColor = Colors.softPurple
        navigationItem.leftBarButtonItem = adventureButton
        
        // 右侧：更多功能菜单
        let menuButton = UIBarButtonItem(
            image: UIImage(systemName: "ellipsis.circle"),
            style: .plain,
            target: self,
            action: #selector(menuButtonTapped)
        )
        menuButton.tintColor = Colors.deepTeal
        navigationItem.rightBarButtonItem = menuButton
    }
    
    // MARK: - Update UI
    private func updateUI() {
        let pet = petManager.currentPet
        
        // 更新宠物 GIF（根据状态）
        updatePetGif(for: pet.state)
        
        // 更新进度条
        energyProgressView.setProgress(Float(pet.energy) / 100.0, animated: true)
        energyLabel.text = "⚡ 能量 \(pet.energy)%"
        
        happinessProgressView.setProgress(Float(pet.happiness) / 100.0, animated: true)
        happinessLabel.text = "❤️ 快乐 \(pet.happiness)%"
    }
    
    private func updatePetGif(for state: PetState) {
        let pet = petManager.currentPet
        let gifName: String
        
        // 2.0版本：根据状态和情绪选择动画
        switch state {
        case .idle:
            // 根据情绪选择不同的待机动画
            switch pet.mood {
            case .happy:
                gifName = "cat_happy"
            case .normal:
                gifName = "cat_idle"
            case .sleepy:
                gifName = "cat_sleeping"
            case .curious:
                gifName = "cat_happy"  // 好奇时使用开心动画
            case .excited:
                gifName = "cat_happy"
            case .sad:
                gifName = "cat_idle"
            }
        case .playing:
            gifName = "cat_happy"
        case .sleeping:
            gifName = "cat_sleeping"
        case .eating:
            gifName = "cat_eating"
        }
        
        petImageView.loadGif(name: gifName)
    }
    
    // MARK: - Actions
    @objc private func petButtonTapped() {
        hapticManager.playHaptic(.soft)
        audioManager.playSound(.pet)
        
        // 按钮点击动画反馈
        petButton.springAnimation(scale: 1.1)
        
        petManager.currentPet.pet()
        petManager.savePetState()
        
        // 显示抚摸动画
        petImageView.loadGif(name: "cat_petting")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.updateUI()
        }
        
        updateUI()
    }
    
    @objc private func feedButtonTapped() {
        hapticManager.playHaptic(.medium)
        audioManager.playSound(.feed)
        
        // 按钮点击动画反馈
        feedButton.springAnimation(scale: 1.1)
        
        petManager.currentPet.feed()
        petManager.savePetState()
        
        // 显示进食动画
        petImageView.loadGif(name: "cat_eating")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.updateUI()
        }
        
        updateUI()
    }
    
    @objc private func playButtonTapped() {
        hapticManager.playHaptic(.medium)
        audioManager.playSound(.play)
        
        // 按钮点击动画反馈
        playButton.springAnimation(scale: 1.1)
        
        petManager.currentPet.play()
        petManager.savePetState()
        
        // 显示开心动画
        petImageView.loadGif(name: "cat_happy")
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            self.updateUI()
        }
        
        updateUI()
    }
    
    @objc private func sleepButtonTapped() {
        hapticManager.playHaptic(.soft)
        audioManager.playSound(.sleep)
        
        // 让宠物进入睡眠状态
        let pet = petManager.currentPet
        pet.sleep()
        petManager.savePetState()
        
        // 按钮点击动画反馈
        sleepButton.springAnimation(scale: 1.1)
        
        // 导航到睡眠页面
        let sleepVC = SleepViewController()
        sleepVC.modalPresentationStyle = .fullScreen
        present(sleepVC, animated: true)
    }
    
    @objc private func fishButtonTapped() {
        hapticManager.playHaptic(.soft)
        feedButtonTapped() // 投喂鱼
    }
    
    @objc private func cookieButtonTapped() {
        hapticManager.playHaptic(.soft)
        feedButtonTapped() // 投喂饼干
    }
    
    @objc private func adventureButtonTapped() {
        hapticManager.playHaptic(.medium)
        
        // 检查是否有进行中的冒险
        if AdventureManager.shared.currentAdventure != nil {
            // 显示冒险进行中的提示
            let alert = UIAlertController(
                title: "⏳ 冒险进行中",
                message: "冒险还在进行中，请稍候...",
                preferredStyle: .alert
            )
            alert.addAction(UIAlertAction(title: "查看详情", style: .default) { [weak self] _ in
                self?.presentAdventureViewController()
            })
            alert.addAction(UIAlertAction(title: "取消", style: .cancel))
            present(alert, animated: true)
            return
        }
        
        // 打开冒险界面
        presentAdventureViewController()
    }
    
    @objc private func menuButtonTapped() {
        hapticManager.playHaptic(.soft)
        
        let alert = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        
        // 外观定制
        alert.addAction(UIAlertAction(title: "🎨 外观定制", style: .default) { [weak self] _ in
            self?.presentCustomizationViewController()
        })
        
        // 收藏图鉴
        alert.addAction(UIAlertAction(title: "📚 收藏图鉴", style: .default) { [weak self] _ in
            self?.presentCollectionViewController()
        })
        
        // 声音开关
        alert.addAction(UIAlertAction(
            title: audioManager.getSoundEnabled() ? "🔇 关闭声音" : "🔊 开启声音",
            style: .default
        ) { [weak self] _ in
            self?.audioManager.toggleSound()
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
    }
    
    private func presentAdventureViewController() {
        let adventureVC = AdventureViewController()
        let navController = UINavigationController(rootViewController: adventureVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
    
    private func presentCustomizationViewController() {
        let customizationVC = PetCustomizationViewController()
        let navController = UINavigationController(rootViewController: customizationVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }
    
    private func presentCollectionViewController() {
        let collectionVC = CollectionViewController()
        let navController = UINavigationController(rootViewController: collectionVC)
        navController.modalPresentationStyle = .pageSheet
        present(navController, animated: true)
    }
}
