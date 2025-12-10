//
//  MainViewController.swift
//  Mochi
//
//  主界面控制器
//

import UIKit

class MainViewController: UIViewController {
    
    // MARK: - UI Components
    private let statusLabel = UILabel()
    private let energyLabel = UILabel()
    private let happinessLabel = UILabel()
    
    // MARK: - Properties
    private let petManager = PetManager.shared
    private let hapticManager = HapticManager.shared
    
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
        view.backgroundColor = Colors.mintGreen
        
        // 状态标签
        statusLabel.translatesAutoresizingMaskIntoConstraints = false
        statusLabel.text = "Hi～主人"
        statusLabel.font = Fonts.title
        statusLabel.textColor = Colors.deepTeal
        statusLabel.textAlignment = .center
        view.addSubview(statusLabel)
        
        // 能量标签
        energyLabel.translatesAutoresizingMaskIntoConstraints = false
        energyLabel.font = Fonts.body
        energyLabel.textColor = Colors.deepTeal
        energyLabel.textAlignment = .center
        view.addSubview(energyLabel)
        
        // 快乐度标签
        happinessLabel.translatesAutoresizingMaskIntoConstraints = false
        happinessLabel.font = Fonts.body
        happinessLabel.textColor = Colors.deepTeal
        happinessLabel.textAlignment = .center
        view.addSubview(happinessLabel)
        
        NSLayoutConstraint.activate([
            statusLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            statusLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 100),
            
            energyLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            energyLabel.topAnchor.constraint(equalTo: statusLabel.bottomAnchor, constant: Layout.spacingLarge),
            
            happinessLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            happinessLabel.topAnchor.constraint(equalTo: energyLabel.bottomAnchor, constant: Layout.spacingMedium)
        ])
    }
    
    private func setupNavigationBar() {
        // 导航栏标题
        navigationItem.title = "Mochi"
        
        // 左侧：冒险按钮
        let adventureButton = UIBarButtonItem(
            title: "冒险",
            style: .plain,
            target: self,
            action: #selector(adventureButtonTapped)
        )
        adventureButton.tintColor = Colors.softPurple
        navigationItem.leftBarButtonItem = adventureButton
        
        // 右侧：声音按钮（占位，可根据需要实现）
        let soundButton = UIBarButtonItem(
            image: UIImage(systemName: "speaker.wave.3.fill"),
            style: .plain,
            target: self,
            action: #selector(soundButtonTapped)
        )
        soundButton.tintColor = Colors.deepTeal
        navigationItem.rightBarButtonItem = soundButton
    }
    
    // MARK: - Update UI
    private func updateUI() {
        let pet = petManager.currentPet
        energyLabel.text = "⚡️ 能量: \(pet.energy)%"
        happinessLabel.text = "❤️ 快乐: \(pet.happiness)%"
    }
    
    // MARK: - Actions
    @objc private func adventureButtonTapped() {
        hapticManager.playHaptic(.medium)
        
        // 检查是否有进行中的冒险
        if let adventure = AdventureManager.shared.currentAdventure {
            // 显示冒险进行中的提示
            let scenes = AdventureManager.shared.getAvailableScenes()
            if let scene = scenes.first(where: { $0.id == adventure.sceneId }) {
                let elapsed = Date().timeIntervalSince(adventure.startTime)
                let remaining = max(0, scene.duration - elapsed)
                let minutes = Int(remaining) / 60
                let seconds = Int(remaining) % 60
                
                let alert = UIAlertController(
                    title: "⏳ 冒险进行中",
                    message: "\(scene.name) 还在进行中...\n剩余时间: \(minutes)分\(seconds)秒",
                    preferredStyle: .alert
                )
                alert.addAction(UIAlertAction(title: "查看详情", style: .default) { [weak self] _ in
                    self?.presentAdventureViewController()
                })
                alert.addAction(UIAlertAction(title: "取消", style: .cancel))
                present(alert, animated: true)
                return
            }
        }
        
        // 打开冒险界面
        presentAdventureViewController()
    }
    
    @objc private func soundButtonTapped() {
        hapticManager.playHaptic(.soft)
        // TODO: 实现声音开关功能
    }
    
    private func presentAdventureViewController() {
        let adventureVC = AdventureViewController()
        let navController = UINavigationController(rootViewController: adventureVC)
        navController.modalPresentationStyle = .fullScreen
        present(navController, animated: true)
    }
}



