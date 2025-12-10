//
//  AudioManager.swift
//  Mochi
//
//  Created by 张弦 on 2025/11/4.
//

import AVFoundation
import UIKit

// MARK: - 白噪音类型
enum WhiteNoiseType: String {
    case stream = "纯净溪水"
    case ocean = "宁静的海"
    case rain = "午夜雨声"
    case forest = "森林黎明"
    
    var fileName: String {
        switch self {
        case .stream: return "stream_sound"
        case .ocean: return "ocean_calm"
        case .rain: return "rain_midnight"
        case .forest: return "forest_dawn"
        }
    }
}

// MARK: - 音效类型
enum SoundType: String {
    case pet = "pet_sound"          // 抚摸音效
    case feed = "feed_sound"        // 喂食音效
    case play = "play_sound"        // 玩耍音效
    case sleep = "sleep_sound"      // 睡眠音效
    case happy = "happy_sound"      // 开心音效
    case meow = "meow_sound"        // 猫叫音效
    case bark = "bark_sound"        // 狗叫音效
    case purr = "purr_sound"        // 呼噜音效
}

class AudioManager {
    static let shared = AudioManager()
    
    private var audioPlayers: [String: AVAudioPlayer] = [:]
    private var backgroundMusicPlayer: AVAudioPlayer?
    
    // TTS 合成器
    private let speechSynthesizer = AVSpeechSynthesizer()
    private var currentUtterance: AVSpeechUtterance?
    
    // 白噪音播放器
    private var whiteNoisePlayer: AVAudioPlayer?
    
    private var isSoundEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: "soundEnabled") }
        set { UserDefaults.standard.set(newValue, forKey: "soundEnabled") }
    }
    
    private init() {
        setupAudioSession()
        // 默认开启声音
        if UserDefaults.standard.object(forKey: "soundEnabled") == nil {
            isSoundEnabled = true
        }
    }
    
    // MARK: - 音频会话设置
    private func setupAudioSession() {
        do {
            // 使用 .playback 类别，支持后台播放，不受静音开关影响
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            print("✅ 音频会话初始化成功")
        } catch {
            print("❌ 音频会话初始化失败: \(error)")
        }
    }
    
    // MARK: - 播放音效
    func playSound(_ type: SoundType, volume: Float = 1.0) {
        guard isSoundEnabled else { return }
        
        // 如果找不到音频文件，使用系统音效代替
        if let soundID = getSystemSoundID(for: type) {
            AudioServicesPlaySystemSound(soundID)
            return
        }
        
        // 尝试加载自定义音频文件（如果有的话）
        guard let url = Bundle.main.url(forResource: type.rawValue, withExtension: "mp3") else {
            print("⚠️ 找不到音频文件: \(type.rawValue)")
            return
        }
        
        do {
            let player = try AVAudioPlayer(contentsOf: url)
            player.volume = volume
            player.prepareToPlay()
            player.play()
            
            audioPlayers[type.rawValue] = player
        } catch {
            print("❌ 播放音效失败: \(error)")
        }
    }
    
    // MARK: - 使用系统音效作为替代
    private func getSystemSoundID(for type: SoundType) -> SystemSoundID? {
        switch type {
        case .pet:
            return 1104 // Tock
        case .feed:
            return 1103 // Tink
        case .play:
            return 1057 // Swish
        case .sleep:
            return 1107 // HealthNotification
        case .happy:
            return 1054 // Anticipate
        case .meow, .bark:
            return 1025 // PINKeyPressed
        case .purr:
            return 1023 // Shake
        }
    }
    
    // MARK: - 播放背景音乐
    func playBackgroundMusic(named fileName: String, volume: Float = 0.3) {
        guard isSoundEnabled else { return }
        
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("⚠️ 找不到背景音乐文件: \(fileName)")
            return
        }
        
        do {
            backgroundMusicPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundMusicPlayer?.numberOfLoops = -1 // 无限循环
            backgroundMusicPlayer?.volume = volume
            backgroundMusicPlayer?.prepareToPlay()
            backgroundMusicPlayer?.play()
        } catch {
            print("❌ 播放背景音乐失败: \(error)")
        }
    }
    
    // MARK: - 停止背景音乐
    func stopBackgroundMusic() {
        backgroundMusicPlayer?.stop()
        backgroundMusicPlayer = nil
    }
    
    // MARK: - 音量控制
    func setVolume(_ volume: Float) {
        audioPlayers.values.forEach { $0.volume = volume }
        backgroundMusicPlayer?.volume = volume
    }
    
    // MARK: - 声音开关
    func toggleSound() {
        isSoundEnabled.toggle()
        if !isSoundEnabled {
            stopBackgroundMusic()
            audioPlayers.values.forEach { $0.stop() }
        }
    }
    
    func setSoundEnabled(_ enabled: Bool) {
        isSoundEnabled = enabled
        if !enabled {
            stopBackgroundMusic()
        }
    }
    
    func getSoundEnabled() -> Bool {
        return isSoundEnabled
    }
    
    // MARK: - 便捷方法
    func playPetSound() {
        playSound(.pet, volume: 0.5)
    }
    
    func playFeedSound() {
        playSound(.feed, volume: 0.6)
    }
    
    func playPlaySound() {
        playSound(.play, volume: 0.7)
    }
    
    func playSleepSound() {
        playSound(.sleep, volume: 0.4)
    }
    
    func playHappySound() {
        playSound(.happy, volume: 0.6)
    }
    
    // MARK: - 助眠摇篮曲（音频播放）
    
    /// 播放指定的摇篮曲
    func playLullaby(fileName: String) {
        guard isSoundEnabled else {
            print("⚠️ 声音已禁用")
            return
        }
        
        // 停止之前的播放
        stopTTS()
        backgroundMusicPlayer?.stop()
        
        // 尝试加载摇篮曲音频文件
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("⚠️ 找不到摇篮曲: \(fileName).mp3")
            print("💡 请将音频文件添加到项目中")
            return
        }
        
        do {
            // 播放摇篮曲
            backgroundMusicPlayer = try AVAudioPlayer(contentsOf: url)
            backgroundMusicPlayer?.numberOfLoops = 0  // 播放一次
            backgroundMusicPlayer?.volume = 0.6
            backgroundMusicPlayer?.prepareToPlay()
            backgroundMusicPlayer?.play()
            
            print("✅ 开始播放摇篮曲: \(fileName)")
        } catch {
            print("❌ 播放摇篮曲失败: \(error)")
        }
    }
    
    /// 播放助眠摇篮曲（保留兼容性，随机播放）
    func playBedtimeStory(completion: (() -> Void)? = nil) {
        // 随机选择一首
        let lullabyIndex = Int.random(in: 1...2)
        playLullaby(fileName: "lullaby_\(lullabyIndex)")
    }
    
    /// 使用 TTS 播放文字
    func playTTS(text: String, completion: (() -> Void)? = nil) {
        // 停止当前播放
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        // 创建语音
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
        utterance.rate = 0.45  // 慢速，舒缓
        utterance.pitchMultiplier = 1.1  // 略微提高音调，更温柔
        utterance.volume = 0.7
        
        currentUtterance = utterance
        speechSynthesizer.speak(utterance)
        
        print("🗣️ 播放晚安故事...")
    }
    
    /// 停止 TTS
    func stopTTS() {
        speechSynthesizer.stopSpeaking(at: .immediate)
    }
    
    /// 获取晚安故事库
    private func getBedtimeStories() -> [String] {
        return [
            "夜晚来临，天空变成了深蓝色。小星星一颗一颗地出现，对着 Mochi 眨眼睛。月亮婆婆轻轻地说：该睡觉了。Mochi 找到最舒服的姿势，蜷成一团。呼吸慢慢变得平稳，身体放松下来。一切都很安静，很美好。慢慢地，慢慢地，进入梦乡。晚安。",
            
            "森林里的小动物们都睡着了。小兔子在洞里，小鸟在巢里，Mochi 在温暖的窝里。外面的世界静悄悄的，只有风轻轻吹过树叶。沙沙沙，沙沙沙。多么温柔的声音啊。Mochi 闭上眼睛，感受着夜晚的宁静。一切烦恼都消失了。现在，只需要好好休息。晚安，明天又是美好的一天。",
            
            "海边的夜晚，海浪轻轻拍打着沙滩。哗啦，哗啦。Mochi 听着这温柔的声音，感到无比放松。月光洒在海面上，闪闪发光。一切都是那么平静，那么安详。深呼吸，慢慢呼气。身体越来越轻松，眼皮越来越重。让海浪的声音陪伴你入睡。晚安，做个甜甜的梦。",
            
            "雨滴轻轻地落在窗外，滴答，滴答。Mochi 躺在温暖的地方，听着雨声。这是最好的催眠曲。雨水冲走了一天的疲惫，带来了新的宁静。Mochi 感到很舒服，很安心。慢慢地，意识变得模糊。雨还在下，轻柔而持续。让雨声带你进入梦的世界。晚安，好梦。"
        ]
    }
    
    // MARK: - 白噪音播放（真实音频文件）
    
    /// 播放白噪音（循环）
    func playWhiteNoise(_ type: WhiteNoiseType) {
        guard isSoundEnabled else {
            print("⚠️ 声音已禁用，请在设置中开启声音")
            return
        }
        
        // 先停止之前的白噪音
        stopWhiteNoise()
        
        // 确保音频会话激活
        setupAudioSession()
        
        print("🌊 播放白噪音：\(type.rawValue)")
        
        // 使用新的文件名映射
        let fileName = type.fileName
        
        // 尝试从 Bundle 加载音频文件
        if let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") {
            // 找到真实音频文件
            do {
                whiteNoisePlayer = try AVAudioPlayer(contentsOf: url)
                whiteNoisePlayer?.numberOfLoops = -1  // 无限循环
                whiteNoisePlayer?.volume = 0.6        // 适中音量
                whiteNoisePlayer?.prepareToPlay()
                whiteNoisePlayer?.play()
                
                print("✅ 开始播放真实白噪音: \(type.rawValue)")
            } catch {
                print("❌ 播放白噪音失败: \(error)")
            }
        } else {
            // 临时方案：使用 TTS 模拟白噪音提示
            print("⚠️ 找不到音频文件 \(fileName).mp3，使用临时提示")
            
            let message: String
            switch type {
            case .stream:
                message = "纯净溪水...潺潺流淌...清脆的水流声...叮咚叮咚...溪水在石间跳跃...如此清澈...如此宁静..."
            case .ocean:
                message = "宁静的海...温柔的海浪...呼...退潮...又涌来...循环往复...平静而舒缓..."
            case .rain:
                message = "午夜雨声...滴答滴答...雨水轻柔地落下...沙沙沙...让人放松...淅淅沥沥...安静地下着雨..."
            case .forest:
                message = "森林黎明...鸟儿在歌唱...啾啾啾...树叶沙沙作响...晨曦中的大自然...充满生机..."
            }
            
            // 使用 TTS 慢速播放，营造氛围
            let utterance = AVSpeechUtterance(string: message)
            utterance.voice = AVSpeechSynthesisVoice(language: "zh-CN")
            utterance.rate = 0.3  // 很慢，营造氛围
            utterance.volume = 0.5
            speechSynthesizer.speak(utterance)
            
            print("💡 临时方案：使用语音描述。请添加真实音频文件以获得最佳体验")
        }
    }
    
    /// 停止白噪音
    func stopWhiteNoise() {
        whiteNoisePlayer?.stop()
        whiteNoisePlayer = nil
        
        // 如果在播放临时TTS，也停止
        if speechSynthesizer.isSpeaking {
            speechSynthesizer.stopSpeaking(at: .immediate)
        }
        
        print("🔇 停止白噪音")
    }
}

