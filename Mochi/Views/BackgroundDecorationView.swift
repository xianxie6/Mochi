//
//  BackgroundDecorationView.swift
//  Mochi - Finch 风格背景装饰
//
//  Created by 张弦 on 2025/11/4.
//

import UIKit

class BackgroundDecorationView: UIView {
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isUserInteractionEnabled = false
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func draw(_ rect: CGRect) {
        super.draw(rect)
        
        guard let context = UIGraphicsGetCurrentContext() else { return }
        
        // 绘制简单的装饰元素（Finch风格）
        drawClouds(in: context, rect: rect)
        drawGrass(in: context, rect: rect)
    }
    
    // 绘制云朵
    private func drawClouds(in context: CGContext, rect: CGRect) {
        context.setFillColor(Colors.pureWhite.withAlphaComponent(0.3).cgColor)
        
        // 左上角云朵
        drawCloud(in: context, center: CGPoint(x: rect.width * 0.15, y: rect.height * 0.15), size: 40)
        
        // 右上角云朵
        drawCloud(in: context, center: CGPoint(x: rect.width * 0.85, y: rect.height * 0.12), size: 35)
    }
    
    private func drawCloud(in context: CGContext, center: CGPoint, size: CGFloat) {
        // 简单的云朵（3个圆组成）
        context.addArc(center: CGPoint(x: center.x - size * 0.3, y: center.y),
                      radius: size * 0.4,
                      startAngle: 0,
                      endAngle: .pi * 2,
                      clockwise: true)
        context.fillPath()
        
        context.addArc(center: CGPoint(x: center.x + size * 0.3, y: center.y),
                      radius: size * 0.4,
                      startAngle: 0,
                      endAngle: .pi * 2,
                      clockwise: true)
        context.fillPath()
        
        context.addArc(center: CGPoint(x: center.x, y: center.y - size * 0.2),
                      radius: size * 0.5,
                      startAngle: 0,
                      endAngle: .pi * 2,
                      clockwise: true)
        context.fillPath()
    }
    
    // 绘制底部装饰区域
    private func drawGrass(in context: CGContext, rect: CGRect) {
        let grassY = rect.height * 0.75
        
        // 底部淡紫蓝色弧线 #8C96FF
        let bottomColor = UIColor(red: 0x8C/255.0, green: 0x96/255.0, blue: 0xFF/255.0, alpha: 1.0)
        context.setFillColor(bottomColor.cgColor)
        let grassPath = UIBezierPath()
        grassPath.move(to: CGPoint(x: 0, y: grassY))
        grassPath.addQuadCurve(to: CGPoint(x: rect.width, y: grassY),
                              controlPoint: CGPoint(x: rect.width / 2, y: grassY - 20))
        grassPath.addLine(to: CGPoint(x: rect.width, y: rect.height))
        grassPath.addLine(to: CGPoint(x: 0, y: rect.height))
        grassPath.close()
        grassPath.fill()
    }
}

