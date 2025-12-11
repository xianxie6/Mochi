//
//  SleepViewController.swift
//  Mochi
//
//  睡眠页面 - 显示睡眠界面，支持摇篮曲和白噪音
//

import UIKit

class SleepViewController: UIViewController {
    
    // MARK: - UI Components
    // 背景视图（深蓝色星空）
    private let backgroundView = UIView()
    
    // 大时钟
    private let timeLabel = UILabel()
    
    // 睡眠卡片
    private let sleepCardView = UIView()
    private let sleepCardImageView = UIImageView()
    private let sleepTitleLabel = UILabel()
    
    // 睡觉的猫咪
    private let sleepingCatImageView = UIImageView()
    
    // 功能按钮
    private let lullabyButton = UIButton(type: .system)
    private let whiteNoiseButton = UIButton(type: .system)
    
    // 唤醒提示
    private let wakeUpLabel = UILabel()
    
    // MARK: - Properties
    private let audioManager = AudioManager.shared
    private let petManager = PetManager.shared
    private var timeTimer: Timer?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
        setupConstraints()
        startTimeUpdate()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        // 隐藏导航栏
        navigationController?.setNavigationBarHidden(true, animated: animated)
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        // 显示导航栏
        navigationController?.setNavigationBarHidden(false, animated: animated)
        // 停止定时器
        timeTimer?.invalidate()
    }
    
    deinit {
        timeTimer?.invalidate()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        // 深蓝色星空背景
        setupBackground()
        
        // 大时钟
        setupTimeLabel()
        
        // 睡眠卡片
        setupSleepCard()
        
        // 睡觉的猫咪
        setupSleepingCat()
        
        // 功能按钮
        setupActionButtons()
        
        // 唤醒提示
        setupWakeUpLabel()
        
        // 添加点击手势（唤醒）
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        view.addGestureRecognizer(tapGesture)
    }
    
    private func setupBackground() {
        // 深蓝色渐变背景（模拟星空）
        let gradientLayer = CAGradientLayer()
        gradientLayer.colors = [
            UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 1.0).cgColor,  // 深蓝
            UIColor(red: 0.05, green: 0.05, blue: 0.2, alpha: 1.0).cgColor  // 更深蓝
        ]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)
        backgroundView.layer.insertSublayer(gradientLayer, at: 0)
        backgroundView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(backgroundView)
        
        // 在 viewDidLayoutSubviews 中更新 frame
        DispatchQueue.main.async {
            gradientLayer.frame = self.backgroundView.bounds
        }
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        if let gradientLayer = backgroundView.layer.sublayers?.first as? CAGradientLayer {
            gradientLayer.frame = backgroundView.bounds
        }
    }
    
    private func setupTimeLabel() {
        timeLabel.translatesAutoresizingMaskIntoConstraints = false
        timeLabel.font = .systemFont(ofSize: 72, weight: .light)
        timeLabel.textColor = .white
        timeLabel.textAlignment = .center
        updateTime()
        view.addSubview(timeLabel)
    }
    
    private func setupSleepCard() {
        sleepCardView.translatesAutoresizingMaskIntoConstraints = false
        sleepCardView.backgroundColor = .clear
        sleepCardView.layer.cornerRadius = 20
        view.addSubview(sleepCardView)
        
        // 睡眠背景图片
        sleepCardImageView.translatesAutoresizingMaskIntoConstraints = false
        sleepCardImageView.contentMode = .scaleAspectFill
        sleepCardImageView.layer.cornerRadius = 20
        sleepCardImageView.clipsToBounds = true
        if let image = UIImage(named: "sleep_background") {
            sleepCardImageView.image = image
        } else {
            // 如果没有图片，使用渐变背景
            let gradientLayer = CAGradientLayer()
            gradientLayer.colors = [
                UIColor(red: 0.3, green: 0.4, blue: 0.6, alpha: 1.0).cgColor,
                UIColor(red: 0.2, green: 0.3, blue: 0.5, alpha: 1.0).cgColor
            ]
            sleepCardImageView.layer.insertSublayer(gradientLayer, at: 0)
            DispatchQueue.main.async {
                gradientLayer.frame = self.sleepCardImageView.bounds
            }
        }
        sleepCardView.addSubview(sleepCardImageView)
        
        // "Sleep Mochi" 标题
        sleepTitleLabel.translatesAutoresizingMaskIntoConstraints = false
        sleepTitleLabel.text = "Sleep Mochi"
        sleepTitleLabel.font = .systemFont(ofSize: 28, weight: .medium)
        sleepTitleLabel.textColor = UIColor(red: 1.0, green: 0.9, blue: 0.7, alpha: 1.0)  // 淡黄色
        sleepTitleLabel.textAlignment = .center
        sleepCardView.addSubview(sleepTitleLabel)
    }
    
    private func setupSleepingCat() {
        sleepingCatImageView.translatesAutoresizingMaskIntoConstraints = false
        sleepingCatImageView.contentMode = .scaleAspectFit
        sleepingCatImageView.loadGif(name: "cat_sleeping")
        view.addSubview(sleepingCatImageView)
    }
    
    private func setupActionButtons() {
        // 助眠摇篮曲按钮
        lullabyButton.translatesAutoresizingMaskIntoConstraints = false
        lullabyButton.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 0.8)
        lullabyButton.layer.cornerRadius = 16
        lullabyButton.addTarget(self, action: #selector(lullabyButtonTapped), for: .touchUpInside)
        
        // 按钮内容（使用 StackView）
        let lullabyStackView = UIStackView()
        lullabyStackView.axis = .vertical
        lullabyStackView.alignment = .center
        lullabyStackView.spacing = 8
        
        let lullabyIcon = UILabel()
        lullabyIcon.text = "🌙⭐"
        lullabyIcon.font = .systemFont(ofSize: 40)
        lullabyIcon.textAlignment = .center
        
        let lullabyLabel = UILabel()
        lullabyLabel.text = "助眠摇篮曲"
        lullabyLabel.font = .systemFont(ofSize: 16, weight: .medium)
        lullabyLabel.textColor = .white
        lullabyLabel.textAlignment = .center
        
        lullabyStackView.addArrangedSubview(lullabyIcon)
        lullabyStackView.addArrangedSubview(lullabyLabel)
        lullabyStackView.translatesAutoresizingMaskIntoConstraints = false
        lullabyButton.addSubview(lullabyStackView)
        
        NSLayoutConstraint.activate([
            lullabyStackView.centerXAnchor.constraint(equalTo: lullabyButton.centerXAnchor),
            lullabyStackView.centerYAnchor.constraint(equalTo: lullabyButton.centerYAnchor),
            lullabyStackView.leadingAnchor.constraint(equalTo: lullabyButton.leadingAnchor, constant: 16),
            lullabyStackView.trailingAnchor.constraint(equalTo: lullabyButton.trailingAnchor, constant: -16)
        ])
        
        view.addSubview(lullabyButton)
        
        // 白噪音按钮
        whiteNoiseButton.translatesAutoresizingMaskIntoConstraints = false
        whiteNoiseButton.backgroundColor = UIColor(red: 0.1, green: 0.1, blue: 0.3, alpha: 0.8)
        whiteNoiseButton.layer.cornerRadius = 16
        whiteNoiseButton.addTarget(self, action: #selector(whiteNoiseButtonTapped), for: .touchUpInside)
        
        // 按钮内容
        let whiteNoiseStackView = UIStackView()
        whiteNoiseStackView.axis = .vertical
        whiteNoiseStackView.alignment = .center
        whiteNoiseStackView.spacing = 8
        
        let whiteNoiseIcon = UILabel()
        whiteNoiseIcon.text = "🌙🦉"
        whiteNoiseIcon.font = .systemFont(ofSize: 40)
        whiteNoiseIcon.textAlignment = .center
        
        let whiteNoiseLabel = UILabel()
        whiteNoiseLabel.text = "白噪音"
        whiteNoiseLabel.font = .systemFont(ofSize: 16, weight: .medium)
        whiteNoiseLabel.textColor = .white
        whiteNoiseLabel.textAlignment = .center
        
        whiteNoiseStackView.addArrangedSubview(whiteNoiseIcon)
        whiteNoiseStackView.addArrangedSubview(whiteNoiseLabel)
        whiteNoiseStackView.translatesAutoresizingMaskIntoConstraints = false
        whiteNoiseButton.addSubview(whiteNoiseStackView)
        
        NSLayoutConstraint.activate([
            whiteNoiseStackView.centerXAnchor.constraint(equalTo: whiteNoiseButton.centerXAnchor),
            whiteNoiseStackView.centerYAnchor.constraint(equalTo: whiteNoiseButton.centerYAnchor),
            whiteNoiseStackView.leadingAnchor.constraint(equalTo: whiteNoiseButton.leadingAnchor, constant: 16),
            whiteNoiseStackView.trailingAnchor.constraint(equalTo: whiteNoiseButton.trailingAnchor, constant: -16)
        ])
        
        view.addSubview(whiteNoiseButton)
    }
    
    private func setupWakeUpLabel() {
        wakeUpLabel.translatesAutoresizingMaskIntoConstraints = false
        wakeUpLabel.text = "✨ 轻触屏幕唤醒 ✨"
        wakeUpLabel.font = .systemFont(ofSize: 16, weight: .medium)
        wakeUpLabel.textColor = .white
        wakeUpLabel.textAlignment = .center
        view.addSubview(wakeUpLabel)
    }
    
    private func setupConstraints() {
        NSLayoutConstraint.activate([
            // 背景视图
            backgroundView.topAnchor.constraint(equalTo: view.topAnchor),
            backgroundView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            backgroundView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            backgroundView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // 大时钟
            timeLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            timeLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40),
            
            // 睡眠卡片
            sleepCardView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            sleepCardView.topAnchor.constraint(equalTo: timeLabel.bottomAnchor, constant: 40),
            sleepCardView.widthAnchor.constraint(equalToConstant: 300),
            sleepCardView.heightAnchor.constraint(equalToConstant: 200),
            
            sleepCardImageView.topAnchor.constraint(equalTo: sleepCardView.topAnchor),
            sleepCardImageView.leadingAnchor.constraint(equalTo: sleepCardView.leadingAnchor),
            sleepCardImageView.trailingAnchor.constraint(equalTo: sleepCardView.trailingAnchor),
            sleepCardImageView.bottomAnchor.constraint(equalTo: sleepCardView.bottomAnchor),
            
            sleepTitleLabel.centerXAnchor.constraint(equalTo: sleepCardView.centerXAnchor),
            sleepTitleLabel.centerYAnchor.constraint(equalTo: sleepCardView.centerYAnchor),
            
            // 睡觉的猫咪
            sleepingCatImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            sleepingCatImageView.topAnchor.constraint(equalTo: sleepCardView.bottomAnchor, constant: 20),
            sleepingCatImageView.widthAnchor.constraint(equalToConstant: 150),
            sleepingCatImageView.heightAnchor.constraint(equalToConstant: 150),
            
            // 功能按钮
            lullabyButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: Layout.spacingLarge),
            lullabyButton.bottomAnchor.constraint(equalTo: wakeUpLabel.topAnchor, constant: -Layout.spacingLarge),
            lullabyButton.widthAnchor.constraint(equalToConstant: 150),
            lullabyButton.heightAnchor.constraint(equalToConstant: 120),
            
            whiteNoiseButton.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -Layout.spacingLarge),
            whiteNoiseButton.bottomAnchor.constraint(equalTo: wakeUpLabel.topAnchor, constant: -Layout.spacingLarge),
            whiteNoiseButton.widthAnchor.constraint(equalToConstant: 150),
            whiteNoiseButton.heightAnchor.constraint(equalToConstant: 120),
            
            // 唤醒提示
            wakeUpLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            wakeUpLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -Layout.spacingLarge)
        ])
    }
    
    // MARK: - Time Update
    private func startTimeUpdate() {
        updateTime()
        timeTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.updateTime()
        }
    }
    
    private func updateTime() {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        timeLabel.text = formatter.string(from: Date())
    }
    
    // MARK: - Actions
    @objc private func lullabyButtonTapped() {
        // 播放助眠摇篮曲
        audioManager.playBedtimeStory()
        
        // 按钮反馈
        lullabyButton.springAnimation(scale: 1.05)
    }
    
    @objc private func whiteNoiseButtonTapped() {
        // 显示白噪音选择
        let alert = UIAlertController(title: "选择白噪音", message: nil, preferredStyle: .actionSheet)
        
        alert.addAction(UIAlertAction(title: "纯净溪水", style: .default) { [weak self] _ in
            self?.audioManager.playWhiteNoise(.stream)
        })
        
        alert.addAction(UIAlertAction(title: "宁静的海", style: .default) { [weak self] _ in
            self?.audioManager.playWhiteNoise(.ocean)
        })
        
        alert.addAction(UIAlertAction(title: "午夜雨声", style: .default) { [weak self] _ in
            self?.audioManager.playWhiteNoise(.rain)
        })
        
        alert.addAction(UIAlertAction(title: "森林黎明", style: .default) { [weak self] _ in
            self?.audioManager.playWhiteNoise(.forest)
        })
        
        alert.addAction(UIAlertAction(title: "停止", style: .destructive) { [weak self] _ in
            self?.audioManager.stopWhiteNoise()
        })
        
        alert.addAction(UIAlertAction(title: "取消", style: .cancel))
        
        present(alert, animated: true)
        
        // 按钮反馈
        whiteNoiseButton.springAnimation(scale: 1.05)
    }
    
    @objc private func handleTap() {
        // 唤醒宠物
        petManager.currentPet.wakeUp()
        petManager.savePetState()
        
        // 停止所有音频
        audioManager.stopBackgroundMusic()
        audioManager.stopWhiteNoise()
        audioManager.stopTTS()
        
        // 返回主界面
        dismiss(animated: true)
    }
}




