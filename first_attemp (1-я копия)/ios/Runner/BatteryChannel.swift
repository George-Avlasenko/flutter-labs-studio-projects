import Flutter
import UIKit

class BatteryChannel: NSObject, FlutterPlugin {

    static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "battery_channel", binaryMessenger: registrar.messenger())
        let instance = BatteryChannel()
        channel.setMethodCallHandler(instance.handle)
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if call.method == "getBatteryLevel" {
            result(getBatteryLevel())
        } else {
            result(FlutterMethodNotImplemented)
        }
    }

    private func getBatteryLevel() -> Int {
        UIDevice.current.isBatteryMonitoringEnabled = true
        let level = UIDevice.current.batteryLevel
        if level == -1 { return -1 }
        return Int(level * 100)
    }
}
