//
//  SplashViewController.swift
//  Mochi
//
//  启动闪屏 - 显示欢迎 GIF 和播放猫咪叫声
//

import UIKit
import AVFoundation
import ImageIO

class SplashViewController: UIViewController {
    
    // MARK: - UI Components
    private let welcomeImageView = UIImageView()
    private let titleLabel = UILabel()  // Mochi 标题
    private let audioManager = AudioManager.shared
    
    // 完成回调
    var onComplete: (() -> Void)?
    
    // GIF 时长
    private var gifDuration: TimeInterval = 2.0  // 默认2秒
    
    // 音频播放器（避免被立即释放）
    private var soundPlayer: AVAudioPlayer?
    
    // MARK: - Lifecycle
    override func viewDidLoad() {
        super.viewDidLoad()
        setupUI()
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        startSplashAnimation()
    }
    
    // MARK: - UI Setup
    private func setupUI() {
        // 添加渐变背景 #ADA4F2 → #8F8FFA（上到下）
        addGradientBackground()
        
        // 欢迎 GIF 视图（固定 130x130px）
        welcomeImageView.translatesAutoresizingMaskIntoConstraints = false
        welcomeImageView.contentMode = .scaleAspectFit
        view.addSubview(welcomeImageView)
        
        // 添加闪亮描边（2px）
        addShiningBorder()
        
        // 加载欢迎 GIF
        loadWelcomeGif()
        
        // Mochi 标题标签（GIF 下方 8px）
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        titleLabel.text = "Mochi"
        titleLabel.font = .systemFont(ofSize: 20, weight: .bold)  // 20px 加粗
        titleLabel.textColor = UIColor(red: 0xFF/255.0, green: 0xEC/255.0, blue: 0xCC/255.0, alpha: 1.0)  // #FFECCC
        titleLabel.textAlignment = .center
        view.addSubview(titleLabel)
        
        NSLayoutConstraint.activate([
            // GIF 约束（整体往上移动 50px）
            welcomeImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            welcomeImageView.centerYAnchor.constraint(equalTo: view.centerYAnchor, constant: -50),  // 向上移动 50px
            welcomeImageView.widthAnchor.constraint(equalToConstant: 130),   // 130x130 固定尺寸
            welcomeImageView.heightAnchor.constraint(equalToConstant: 130),
            
            // Mochi 标题约束（GIF 下方 8px）
            titleLabel.topAnchor.constraint(equalTo: welcomeImageView.bottomAnchor, constant: 8),
            titleLabel.centerXAnchor.constraint(equalTo: view.centerXAnchor)
        ])
    }
    
    // MARK: - 添加闪亮描边
    private func addShiningBorder() {
        // 设置圆角
        welcomeImageView.layer.cornerRadius = 20
        
        // 添加白色发光描边（2px）
        welcomeImageView.layer.borderWidth = 2.0
        welcomeImageView.layer.borderColor = UIColor.white.cgColor
        
        // 添加外发光效果（阴影）
        welcomeImageView.layer.shadowColor = UIColor.white.cgColor
        welcomeImageView.layer.shadowOffset = CGSize(width: 0, height: 0)
        welcomeImageView.layer.shadowRadius = 8
        welcomeImageView.layer.shadowOpacity = 0.8
        
        // 为了让阴影和圆角都显示，需要设置 shadowPath
        let shadowPath = UIBezierPath(roundedRect: CGRect(x: -2, y: -2, width: 134, height: 134), cornerRadius: 20)
        welcomeImageView.layer.shadowPath = shadowPath.cgPath
        
        // 添加闪烁动画
        addBorderShineAnimation()
    }
    
    // MARK: - 描边闪烁动画
    private func addBorderShineAnimation() {
        // 描边颜色闪烁
        let colorAnimation = CABasicAnimation(keyPath: "borderColor")
        colorAnimation.fromValue = UIColor.white.cgColor
        colorAnimation.toValue = UIColor.white.withAlphaComponent(0.5).cgColor
        colorAnimation.duration = 1.0
        colorAnimation.autoreverses = true
        colorAnimation.repeatCount = .infinity
        colorAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        welcomeImageView.layer.add(colorAnimation, forKey: "borderShine")
        
        // 外发光闪烁
        let shadowAnimation = CABasicAnimation(keyPath: "shadowOpacity")
        shadowAnimation.fromValue = 0.8
        shadowAnimation.toValue = 0.3
        shadowAnimation.duration = 1.0
        shadowAnimation.autoreverses = true
        shadowAnimation.repeatCount = .infinity
        shadowAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        
        welcomeImageView.layer.add(shadowAnimation, forKey: "shadowShine")
    }
    
    // MARK: - 添加渐变背景
    private func addGradientBackground() {
        let gradientLayer = CAGradientLayer()
        gradientLayer.frame = view.bounds
        
        // 上到下渐变：#ADA4F2（淡紫）→ #8F8FFA（紫蓝）
        let topColor = UIColor(red: 0xAD/255.0, green: 0xA4/255.0, blue: 0xF2/255.0, alpha: 1.0)
        let bottomColor = UIColor(red: 0x8F/255.0, green: 0x8F/255.0, blue: 0xFA/255.0, alpha: 1.0)
        
        gradientLayer.colors = [topColor.cgColor, bottomColor.cgColor]
        gradientLayer.locations = [0.0, 1.0]
        gradientLayer.startPoint = CGPoint(x: 0.5, y: 0)    // 顶部
        gradientLayer.endPoint = CGPoint(x: 0.5, y: 1)      // 底部
        
        view.layer.insertSublayer(gradientLayer, at: 0)
    }
    
    // MARK: - 加载欢迎 GIF
    private func loadWelcomeGif() {
        // 尝试从 Assets Data Set 加载欢迎 GIF
        if let asset = NSDataAsset(name: "welcome_splash") {
            // 获取 GIF 时长
            gifDuration = getGifDuration(from: asset.data) ?? 2.0
            
            // 加载 GIF
            welcomeImageView.image = UIImage.gifImageWithData(asset.data)
            print("✅ 加载欢迎 GIF: welcome_splash，时长: \(gifDuration)秒")
        } else {
            print("⚠️ 找不到 welcome_splash.gif，使用备用图片")
            gifDuration = 2.0
            
            // 备用：显示应用图标或纯色
            welcomeImageView.backgroundColor = UIColor(red: 1.0, green: 0.9, blue: 0.8, alpha: 1.0)
            welcomeImageView.layer.cornerRadius = 30
            welcomeImageView.frame.size = CGSize(width: 100, height: 100)
        }
    }
    
    // MARK: - 获取 GIF 时长
    private func getGifDuration(from data: Data) -> TimeInterval? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            return nil
        }
        
        let count = CGImageSourceGetCount(source)
        var totalDuration: TimeInterval = 0
        
        for i in 0..<count {
            let delay = UIImage.delayForImageAtIndex(i, source: source)
            totalDuration += delay
        }
        
        return totalDuration > 0 ? totalDuration : nil
    }
    
    // MARK: - 启动动画
    private func startSplashAnimation() {
        // 播放猫咪叫声
        playCatMeowSound()
        
        // GIF 和标题立即显示（不淡入，提前出现）
        welcomeImageView.alpha = 1.0
        titleLabel.alpha = 1.0
        
        // 闪屏时长：等待 GIF 完整播放完一遍
        print("⏱️ 闪屏将在 \(gifDuration) 秒后跳转（GIF完整播放）")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + gifDuration) {
            self.fadeOutAndComplete()
        }
    }
    
    // MARK: - 播放猫咪叫声（只播放前3秒，最后1秒渐渐消失）
    private func playCatMeowSound() {
        // 激活音频会话（确保真机能播放）
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ 音频会话已激活")
        } catch {
            print("❌ 音频会话激活失败: \(error)")
        }
        
        // 使用新的抚摸音效
        guard let url = Bundle.main.url(forResource: "cat_petting_sound", withExtension: "mp3") else {
            print("⚠️ 找不到音效: cat_petting_sound.mp3")
            // 备用：使用系统音效
            AudioServicesPlaySystemSound(1025) // PINKeyPressed
            return
        }
        
        do {
            // 保存为实例变量，避免被立即释放
            soundPlayer = try AVAudioPlayer(contentsOf: url)
            soundPlayer?.volume = 0.8
            soundPlayer?.prepareToPlay()
            soundPlayer?.play()
            print("✅ 播放猫叫音效: cat_petting_sound.mp3（前3秒，最后1秒淡出）")
            
            // 2秒后开始淡出（音量从 0.8 降到 0，持续1秒）
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) { [weak self] in
                self?.soundPlayer?.setVolume(0.0, fadeDuration: 1.0)
                print("🔉 音效开始淡出...")
            }
            
            // 3秒后停止播放
            DispatchQueue.main.asyncAfter(deadline: .now() + 3.0) { [weak self] in
                self?.soundPlayer?.stop()
                print("⏹️ 停止音效（3秒）")
            }
        } catch {
            print("❌ 播放音效失败: \(error)")
            AudioServicesPlaySystemSound(1025) // 备用系统音
        }
    }
    
    // MARK: - 淡出并完成
    private func fadeOutAndComplete() {
        // 只让 GIF 和标题淡出，不让整个 view 淡出（避免黑屏）
        UIView.animate(withDuration: 0.3, animations: {
            self.welcomeImageView.alpha = 0
            self.titleLabel.alpha = 0
        }) { _ in
            // 立即完成，不等待
            self.onComplete?()
        }
    }
}

