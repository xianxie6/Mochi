//
//  DesignSystem.swift
//  Mochi - 治愈系设计系统
//
//  Created by 张弦 on 2025/11/4.
//

import UIKit

// MARK: - 色彩系统（Finch 风格）
struct Colors {
    // 主色调 - 清新薄荷绿系
    static let mintGreen = UIColor(hex: "#D4F1E8")        // 薄荷绿 - 主背景（白天）
    static let softTeal = UIColor(hex: "#B8E6D5")         // 柔和青绿 - 备选
    static let paleYellow = UIColor(hex: "#FFF9E6")       // 淡黄色 - 温暖变体
    
    // 强调色 - 柔和温暖
    static let softPurple = UIColor(hex: "#C5A3E0")       // 柔和紫 - 主要按钮
    static let warmOrange = UIColor(hex: "#FFB84D")       // 温暖橙 - 次要按钮
    static let gentlePink = UIColor(hex: "#FFB3BA")       // 温柔粉 - 爱心
    
    // 辅助色
    static let deepTeal = UIColor(hex: "#2C5F5D")         // 深青绿 - 夜间/文字
    static let pureWhite = UIColor(hex: "#FFFFFF")        // 纯白 - 卡片
    static let lightGray = UIColor(hex: "#E8E8E8")        // 浅灰 - 分割线
    static let neutralGray = UIColor(hex: "#A0A0A0")      // 中性灰 - 次要文字
    
    // 宠物颜色 - 柔和版本
    static let softBrown = UIColor(hex: "#D4A373")        // 柔和棕（狗狗）
    static let peachOrange = UIColor(hex: "#FFD4A3")      // 蜜桃橙（猫咪）
    
    // 状态颜色 - Finch 风格
    static let heartPink = UIColor(hex: "#FFB3D9")        // 快乐值 - 粉色
    static let energyYellow = UIColor(hex: "#FFE66D")     // 能量值 - 黄色
    static let hungerOrange = UIColor(hex: "#FFCC80")     // 饥饿值 - 橙色
    
    // 旧的颜色（兼容性）
    static let coralPink = softPurple         // 重定向到柔和紫
    static let heartRed = heartPink
    static let cookieOrange = hungerOrange
    static let creamYellow = mintGreen
    static let skyBlue = softTeal
    static let deepSeaBlue = deepTeal
    
    // 根据时间返回背景色
    static func dayNightBackground() -> UIColor {
        let hour = Calendar.current.component(.hour, from: Date())
        if hour >= 6 && hour < 18 {
            return creamYellow  // 白天 6:00-18:00
        } else {
            return deepSeaBlue  // 夜晚
        }
    }
    
    // 根据背景返回文字颜色
    static func textColor() -> UIColor {
        // 主页背景已改为固定白色 #FDFDFD，所以文字始终使用深色
        return deepTeal  // 深青绿 #2C5F5D - 在白色背景上清晰可见
    }
}

// MARK: - 字体系统
struct Fonts {
    // 标题/重要提示 20pt 中粗体
    static let title = UIFont.systemFont(ofSize: 20, weight: .semibold)
    
    // 正文 16pt 常规体
    static let body = UIFont.systemFont(ofSize: 16, weight: .regular)
    
    // 按钮/状态数值 14pt 常规体
    static let button = UIFont.systemFont(ofSize: 14, weight: .regular)
    
    // 小标签 12pt
    static let caption = UIFont.systemFont(ofSize: 12, weight: .regular)
}

// MARK: - 尺寸系统
struct Layout {
    // 间距
    static let spacingSmall: CGFloat = 8
    static let spacingMedium: CGFloat = 16
    static let spacingLarge: CGFloat = 24
    static let spacingXLarge: CGFloat = 32
    
    // 圆角
    static let cornerRadiusSmall: CGFloat = 8
    static let cornerRadiusMedium: CGFloat = 16
    static let cornerRadiusLarge: CGFloat = 24
    static let cornerRadiusCircle: CGFloat = 1000  // 完全圆形
    
    // 按钮尺寸
    static let buttonSize: CGFloat = 56  // 圆形按钮直径
    static let iconSize: CGFloat = 28    // 图标大小
}

// MARK: - 动画参数
struct Animation {
    static let springDamping: CGFloat = 0.7
    static let springVelocity: CGFloat = 0.5
    static let duration: TimeInterval = 0.3
    static let durationSlow: TimeInterval = 0.6
}

// MARK: - UIColor 扩展（支持 Hex）
extension UIColor {
    convenience init(hex: String) {
        var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")
        
        var rgb: UInt64 = 0
        Scanner(string: hexSanitized).scanHexInt64(&rgb)
        
        let red = CGFloat((rgb & 0xFF0000) >> 16) / 255.0
        let green = CGFloat((rgb & 0x00FF00) >> 8) / 255.0
        let blue = CGFloat(rgb & 0x0000FF) / 255.0
        
        self.init(red: red, green: green, blue: blue, alpha: 1.0)
    }
}

// MARK: - UIView 扩展（快速添加阴影、圆角等）
extension UIView {
    /// 添加柔和阴影
    func addSoftShadow() {
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOffset = CGSize(width: 0, height: 4)
        layer.shadowRadius = 12
        layer.shadowOpacity = 0.08
    }
    
    /// 弹性动画
    func springAnimation(scale: CGFloat = 1.1, completion: (() -> Void)? = nil) {
        UIView.animate(withDuration: Animation.duration,
                      delay: 0,
                      usingSpringWithDamping: Animation.springDamping,
                      initialSpringVelocity: Animation.springVelocity,
                      options: [],
                      animations: {
            self.transform = CGAffineTransform(scaleX: scale, y: scale)
        }) { _ in
            UIView.animate(withDuration: Animation.duration) {
                self.transform = .identity
            } completion: { _ in
                completion?()
            }
        }
    }
    
    /// 脉动动画（心跳效果）
    func pulseAnimation() {
        let pulse = CABasicAnimation(keyPath: "transform.scale")
        pulse.duration = 1.0
        pulse.fromValue = 1.0
        pulse.toValue = 1.15
        pulse.autoreverses = true
        pulse.repeatCount = .infinity
        pulse.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        layer.add(pulse, forKey: "pulse")
    }
}

