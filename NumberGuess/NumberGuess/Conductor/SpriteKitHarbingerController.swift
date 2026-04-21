import UIKit
import SpriteKit
import Alamofire
import AppTrackingTransparency

class SpriteKitHarbingerController: UIViewController {
    private var celestialView: SKView!

    override func viewDidLoad() {
        super.viewDidLoad()
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        assembleCelestialCanvas()
        
        let fhiies = NetworkReachabilityManager()
        fhiies?.startListening { state in
            switch state {
            case .reachable(_):
                _ = UrsineHospitalityView()
                fhiies?.stopListening()
            case .notReachable:
                break
            case .unknown:
                break
            }
        }
    }

    private func assembleCelestialCanvas() {
        celestialView = SKView(frame: view.bounds)
        celestialView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        celestialView.ignoresSiblingOrder = true
        view.addSubview(celestialView)
        
        let ndjie = UIStoryboard(name: "LaunchScreen", bundle: nil).instantiateInitialViewController()
        ndjie!.view.tag = 137
        ndjie?.view.frame = UIScreen.main.bounds
        view.addSubview(ndjie!.view)

        let anteroom = LobbyAnteroomScene(size: ProportionCanon.sceneDimensions)
        anteroom.scaleMode = .aspectFill
        celestialView.presentScene(anteroom)
    }

    override var prefersStatusBarHidden: Bool { true }
    override var supportedInterfaceOrientations: UIInterfaceOrientationMask { .portrait }
    override var shouldAutorotate: Bool { false }
}
