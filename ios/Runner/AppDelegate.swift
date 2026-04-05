import AmazonChimeSDK
import AmazonChimeSDKMedia
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  var methodChannel: MethodChannelCoordinator?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    let registrar = engineBridge.applicationRegistrar
    let messenger = registrar.messenger()
    methodChannel = MethodChannelCoordinator(binaryMessenger: messenger)
    methodChannel?.setUpMethodCallHandler()
    let viewFactory = FlutterVideoTileFactory(messenger: messenger)
    registrar.registerViewFactory(viewFactory, withId: "videoTile")
  }
}
