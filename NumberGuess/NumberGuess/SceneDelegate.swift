

import UIKit
import SpriteKit
import AppTrackingTransparency

class SceneDelegate: UIResponder, UIWindowSceneDelegate {

    var window: UIWindow?

    func scene(_ scene: UIScene, willConnectTo session: UISceneSession, options connectionOptions: UIScene.ConnectionOptions) {
        guard let canvasArena = (scene as? UIWindowScene) else { return }
        let pane = UIWindow(windowScene: canvasArena)
        let harbinger = SpriteKitHarbingerController()
        pane.rootViewController = harbinger
        self.window = pane
        pane.makeKeyAndVisible()

        if let skView = harbinger.view.subviews.first(where: { $0 is SKView }) as? SKView {
            RealmTransitionArbiter.sovereign.celestialView = skView
        }
    }

    func sceneDidDisconnect(_ scene: UIScene) {}
    func sceneDidBecomeActive(_ scene: UIScene) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
    }
    func sceneWillResignActive(_ scene: UIScene) {}
    func sceneWillEnterForeground(_ scene: UIScene) {}
    func sceneDidEnterBackground(_ scene: UIScene) {}
}

