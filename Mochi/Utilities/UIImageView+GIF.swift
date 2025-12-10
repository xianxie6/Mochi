//
//  UIImageView+GIF.swift
//  Mochi
//
//  GIF 加载扩展
//

import UIKit
import ImageIO

extension UIImageView {
    
    /// 从 Assets 中加载 GIF 动画
    func loadGif(name: String) {
        DispatchQueue.global().async {
            if let gifImage = UIImage.gifImageWithName(name) {
                DispatchQueue.main.async {
                    self.image = gifImage
                }
            }
        }
    }
    
    /// 从 URL 加载 GIF 动画
    func loadGif(url: URL) {
        DispatchQueue.global().async {
            if let gifImage = UIImage.gifImageWithURL(url) {
                DispatchQueue.main.async {
                    self.image = gifImage
                }
            }
        }
    }
}

extension UIImage {
    
    /// 从 Assets 加载 GIF（支持 Data Set）
    class func gifImageWithName(_ name: String) -> UIImage? {
        // 首先尝试从 Assets.xcassets 的 Data Set 中加载
        if let asset = NSDataAsset(name: name) {
            print("✅ 从 Assets Data Set 加载 GIF: \(name)")
            return gifImageWithData(asset.data)
        }
        
        // 如果 Data Set 不存在，尝试从 Bundle 中加载
        if let bundleURL = Bundle.main.url(forResource: name, withExtension: "gif") {
            print("✅ 从 Bundle 加载 GIF: \(name).gif")
            return gifImageWithURL(bundleURL)
        }
        
        print("⚠️ 无法找到 GIF: \(name)（既不在 Assets Data Set 中，也不在 Bundle 中）")
        return nil
    }
    
    /// 获取 GIF 的总时长
    class func getGifDuration(_ name: String) -> TimeInterval {
        var gifData: Data?
        
        // 首先尝试从 Assets.xcassets 的 Data Set 中加载
        if let asset = NSDataAsset(name: name) {
            gifData = asset.data
        }
        // 如果 Data Set 不存在，尝试从 Bundle 中加载
        else if let bundleURL = Bundle.main.url(forResource: name, withExtension: "gif"),
                let data = try? Data(contentsOf: bundleURL) {
            gifData = data
        }
        
        guard let data = gifData,
              let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            print("⚠️ 无法获取 GIF 时长: \(name)")
            return 3.0 // 默认3秒
        }
        
        let count = CGImageSourceGetCount(source)
        var totalDuration: TimeInterval = 0
        
        for i in 0..<count {
            let delayTime = delayForImageAtIndex(Int(i), source: source)
            totalDuration += delayTime
        }
        
        print("✅ GIF 时长: \(name) = \(totalDuration)秒")
        return totalDuration
    }
    
    /// 从 URL 加载 GIF
    class func gifImageWithURL(_ url: URL) -> UIImage? {
        guard let imageData = try? Data(contentsOf: url) else {
            print("⚠️ 无法加载 GIF 数据")
            return nil
        }
        
        return gifImageWithData(imageData)
    }
    
    /// 从 Data 加载 GIF
    class func gifImageWithData(_ data: Data) -> UIImage? {
        guard let source = CGImageSourceCreateWithData(data as CFData, nil) else {
            print("⚠️ 无法创建图像源")
            return nil
        }
        
        return UIImage.animatedImageWithSource(source)
    }
    
    /// 创建动画图片
    class func animatedImageWithSource(_ source: CGImageSource) -> UIImage? {
        let count = CGImageSourceGetCount(source)
        var images = [UIImage]()
        var totalDuration: TimeInterval = 0
        
        for i in 0..<count {
            // 获取每一帧图片
            if let cgImage = CGImageSourceCreateImageAtIndex(source, i, nil) {
                let image = UIImage(cgImage: cgImage)
                images.append(image)
                
                // 获取每一帧的持续时间
                let delayTime = UIImage.delayForImageAtIndex(Int(i), source: source)
                totalDuration += delayTime
            }
        }
        
        // 创建动画图片
        return UIImage.animatedImage(with: images, duration: totalDuration)
    }
    
    /// 获取指定帧的延迟时间
    class func delayForImageAtIndex(_ index: Int, source: CGImageSource) -> TimeInterval {
        var delay = 0.1 // 默认延迟
        
        // 获取帧属性
        guard let properties = CGImageSourceCopyPropertiesAtIndex(source, index, nil) as? [String: Any] else {
            return delay
        }
        
        guard let gifProperties = properties[kCGImagePropertyGIFDictionary as String] as? [String: Any] else {
            return delay
        }
        
        // 尝试获取未压缩的延迟时间
        if let unclampedDelay = gifProperties[kCGImagePropertyGIFUnclampedDelayTime as String] as? NSNumber {
            delay = unclampedDelay.doubleValue
        }
        // 否则获取普通延迟时间
        else if let clampedDelay = gifProperties[kCGImagePropertyGIFDelayTime as String] as? NSNumber {
            delay = clampedDelay.doubleValue
        }
        
        // 确保延迟时间合理
        if delay < 0.1 {
            delay = 0.1
        }
        
        return delay
    }
}

