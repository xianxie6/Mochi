//
//  SceneDelegate.swift
//  Mochi
//
//  Created by 张弦 on 2025/11/4.
//

import UIKit

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let windowScene = (scene as? UIWindowScene) else { return }
        
        // 创建窗口
        window = UIWindow(windowScene: windowScene)
        
        // 先显示启动闪屏
        let splashVC = SplashViewController()
        window?.rootViewController = splashVC
        window?.makeKeyAndVisible()
        
        // 闪屏完成后跳转到主界面
        splashVC.onComplete = { [weak self] in
            guard let self = self, let window = self.window else { return }
            
            // 创建主界面
            let mainViewController = MainViewController()
            let navigationController = UINavigationController(rootViewController: mainViewController)
            navigationController.view.alpha = 0  // 先设置为透明
            
            // 切换 rootViewController（无动画）
            window.rootViewController = navigationController
            
            // 淡入主界面（避免黑屏）
            UIView.animate(withDuration: 0.3) {
                navigationController.view.alpha = 1.0
            }
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {
    }

    func sceneDidBecomeActive(_ scene: UIScene) {
    }

    func sceneWillResignActive(_ scene: UIScene) {
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
    }

    func sceneDidEnterBackground(_ scene: UIScene) {
        // 保存宠物状态
        PetManager.shared.savePetState()
    }
}

