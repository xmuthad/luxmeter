import UIKit
import Flutter
import AVFoundation
import CoreImage

@main
@objc class AppDelegate: FlutterAppDelegate {
    private let methodChannelName = "com.luxmeter/light_sensor"
    private let eventChannelName = "com.luxmeter/light_sensor/events"

    private var captureSession: AVCaptureSession?
    private var videoDevice: AVCaptureDevice?
    private var eventSink: FlutterEventSink?
    private var isRunning = false

    private let brightnessToLuxMultiplier: Double = 100.0

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        let controller = window?.rootViewController as! FlutterViewController

        let methodChannel = FlutterMethodChannel(
            name: methodChannelName,
            binaryMessenger: controller.binaryMessenger
        )
        methodChannel.setMethodCallHandler(handleMethodCall)

        let eventChannel = FlutterEventChannel(
            name: eventChannelName,
            binaryMessenger: controller.binaryMessenger
        )
        eventChannel.setStreamHandler(self)

        GeneratedPluginRegistrant.register(with: self)
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    private func handleMethodCall(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "isAvailable":
            result(true)
        case "startListening":
            startLightMeter(result: result)
        case "stopListening":
            stopLightMeter(result: result)
        case "getMaxRange":
            result(100000.0)
        case "getResolution":
            result(1.0)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func startLightMeter(result: @escaping FlutterResult) {
        guard !isRunning else {
            result(true)
            return
        }

        captureSession = AVCaptureSession()
        guard let captureSession = captureSession else {
            result(FlutterError(code: "INIT_ERROR", message: "无法创建会话", details: nil))
            return
        }

        guard let device = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back) else {
            result(FlutterError(code: "NO_CAMERA", message: "无法访问相机", details: nil))
            return
        }
        videoDevice = device

        do {
            let input = try AVCaptureDeviceInput(device: device)
            if captureSession.canAddInput(input) {
                captureSession.addInput(input)
            }

            let output = AVCaptureVideoDataOutput()
            output.setSampleBufferDelegate(self, queue: DispatchQueue(label: "light_meter_queue"))
            if captureSession.canAddOutput(output) {
                captureSession.addOutput(output)
            }

            captureSession.startRunning()
            isRunning = true
            result(true)
        } catch {
            result(FlutterError(code: "SETUP_ERROR", message: error.localizedDescription, details: nil))
        }
    }

    private func stopLightMeter(result: FlutterResult?) {
        captureSession?.stopRunning()
        captureSession = nil
        isRunning = false
        result?(true)
    }

    override func applicationWillTerminate(_ application: UIApplication) {
        stopLightMeter(result: nil)
        super.applicationWillTerminate(application)
    }
}

extension AppDelegate: FlutterStreamHandler {
    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        eventSink = events
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        eventSink = nil
        return nil
    }
}

extension AppDelegate: AVCaptureVideoDataOutputSampleBufferDelegate {
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        guard let imageBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }

        let ciImage = CIImage(cvPixelBuffer: imageBuffer)
        let extent = ciImage.extent
        let inputImage = ciImage.clampedToExtent()

        let filter = CIFilter(name: "CIAreaAverage", parameters: [
            kCIInputImageKey: inputImage,
            kCIInputExtentKey: CIVector(cgRect: extent)
        ])

        guard let outputImage = filter?.outputImage else { return }

        var bitmap = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: kCFNull!])

        context.render(outputImage, toBitmap: &bitmap, rowBytes: 4, bounds: CGRect(x: 0, y: 0, width: 1, height: 1), format: .RGBA8, colorSpace: nil)

        let brightness = Double(bitmap[0])
        let estimatedLux = brightness * brightnessToLuxMultiplier

        DispatchQueue.main.async {
            self.eventSink?(estimatedLux)
        }
    }
}
