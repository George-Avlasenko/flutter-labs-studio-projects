import UIKit
import Flutter

@UIApplicationMain
class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {

        BatteryChannel.register(with: self.registrar(forPlugin: "BatteryChannel")!)

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }
}
BatteryChannel.swift