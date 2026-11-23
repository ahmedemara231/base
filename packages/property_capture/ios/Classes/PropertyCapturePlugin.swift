import Flutter
import UIKit
import ARKit
import AVFoundation
import CryptoKit
import CoreImage
import Darwin

public final class PropertyCapturePlugin: NSObject, FlutterPlugin, FlutterStreamHandler, ARSessionDelegate {
    private var sink: FlutterEventSink?
    private let session = ARSession()
    private let queue = DispatchQueue(label: "sokoun.capture", qos: .userInitiated)
    private let ci = CIContext(options: [.cacheIntermediates: false])
    private let speech = AVSpeechSynthesizer()
    private var sessionId = "", roomId = "", segmentId = "", mode = "walkthrough3d", stationId = ""
    private var folder: URL?
    private var active = false
    private var lastTime: TimeInterval = 0
    private var lastPose: simd_float4x4?, stationPose: simd_float4x4?
    private var lastDirection: SIMD3<Float>?
    private var lastFeatures = Set<String>()
    private var sequence: UInt64 = 0
    private var measuredPose: simd_float4x4?
    private var measuredTime: TimeInterval = 0
    private var storedBytes: Int64 = 0
    private var coachBuffer: CVPixelBuffer?
    private var coachSample: [String: Any] = [:]
    private var coachReceived: TimeInterval = 0
    private var viewportSize = CGSize.zero
    private var viewportOrientation = UIInterfaceOrientation.portrait

    public static func register(with registrar: FlutterPluginRegistrar) {
        let plugin = PropertyCapturePlugin()
        UIDevice.current.isBatteryMonitoringEnabled = true
        registrar.addMethodCallDelegate(plugin, channel: FlutterMethodChannel(name: "sokoun/property_capture", binaryMessenger: registrar.messenger()))
        FlutterEventChannel(name: "sokoun/property_capture/events", binaryMessenger: registrar.messenger()).setStreamHandler(plugin)
        registrar.register(CaptureViewFactory(plugin), withId: "sokoun/property_capture/preview")
        plugin.session.delegate = plugin
        plugin.session.delegateQueue = plugin.queue
        NotificationCenter.default.addObserver(plugin, selector: #selector(plugin.background), name: UIApplication.willResignActiveNotification, object: nil)
    }
    public func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? { sink = events; return nil }
    public func onCancel(withArguments arguments: Any?) -> FlutterError? { sink = nil; pause("listener_detached"); return nil }
    private func emit(_ type: String, _ values: [String: Any] = [:]) {
        sequence += 1
        var event: [String: Any] = ["type": type, "sessionId": sessionId, "roomId": roomId, "trackingSegmentId": segmentId,
                                    "captureMode": mode, "policyVersion": "rgb-tracking-v1", "sequence": String(sequence),
                                    "monotonicNs": String(UInt64(ProcessInfo.processInfo.systemUptime * 1e9))]
        event.merge(values) { _, value in value }
        DispatchQueue.main.async { self.sink?(event) }
    }
    private func capabilities() -> [String: Any] {
        let supported = ARWorldTrackingConfiguration.isSupported
        return ["schemaVersion": 1, "platform": "ios", "cameraAvailable": UIImagePickerController.isSourceTypeAvailable(.camera),
                "cameraPermissionGranted": AVCaptureDevice.authorizationStatus(for: .video) == .authorized,
                "worldTrackingSupported": supported, "worldTrackingReady": active,
                "depthSupported": ARWorldTrackingConfiguration.supportsFrameSemantics(.sceneDepth), "depthEnabled": false,
                "meshReconstructionSupported": ARWorldTrackingConfiguration.supportsSceneReconstruction(.mesh),
                "roomPlanSupported": false, "microphonePermissionGranted": false, "serviceState": supported ? "supported" : "unsupported",
                "captureProfileId": "rgb-tracking-v1", "supportedModes": supported ? ["walkthrough3d", "panorama360"] : [],
                "limitations": ["rgb_only", "release_validation_pending"]]
    }
    private func uuid(_ value: Any?) throws -> String {
        guard let text = value as? String, let uuid = UUID(uuidString: text) else { throw CaptureError.invalid }
        return uuid.uuidString.lowercased()
    }
    private func directory(_ args: [String: Any]) throws -> URL {
        guard let scope = args["scope"] as? String, scope.range(of: "^[0-9a-f]{64}$", options: .regularExpression) != nil else { throw CaptureError.invalid }
        let root = try FileManager.default.url(for: .applicationSupportDirectory, in: .userDomainMask, appropriateFor: nil, create: true)
        return root.appendingPathComponent("property_captures/\(scope)/\(try uuid(args["sessionId"]))", isDirectory: true)
    }
    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        if call.method == "getCapabilities" { result(capabilities()); return }
        if call.method == "requestCameraPermission" {
            AVCaptureDevice.requestAccess(for: .video) { granted in DispatchQueue.main.async { result(granted) } }; return
        }
        queue.async {
            do {
                var output: Any? = nil
                switch call.method {
                case "startSession":
                    guard !self.active, ARWorldTrackingConfiguration.isSupported, AVCaptureDevice.authorizationStatus(for: .video) == .authorized else { throw CaptureError.unavailable }
                    self.session.pause(); self.active = false
                    self.sessionId = try self.uuid(args["sessionId"]); self.roomId = try self.uuid(args["roomId"])
                    self.segmentId = UUID().uuidString.lowercased(); self.folder = try self.directory(args)
                    try FileManager.default.createDirectory(at: self.folder!, withIntermediateDirectories: true,
                        attributes: [.protectionKey: FileProtectionType.completeUntilFirstUserAuthentication])
                    var resource = URLResourceValues(); resource.isExcludedFromBackup = true
                    var privateFolder = self.folder!; try privateFolder.setResourceValues(resource)
                    self.storedBytes = ((try? FileManager.default.contentsOfDirectory(at: privateFolder, includingPropertiesForKeys: [.fileSizeKey])) ?? []).filter { $0.pathExtension == "jpg" }.reduce(0) { $0 + Int64((try? $1.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0) }
                    self.measuredPose = nil; self.measuredTime = 0
                    self.lastTime = 0; self.lastPose = nil; self.lastFeatures = []; self.stationPose = nil
                    self.mode = "walkthrough3d"; self.stationId = ""; self.lastDirection = nil
                    let config = ARWorldTrackingConfiguration()
                    config.worldAlignment = .gravity; config.isAutoFocusEnabled = true
                    // No depth, mesh or second camera session is silently enabled.
                    self.session.run(config, options: [.resetTracking, .removeExistingAnchors])
                    self.active = true
                    output = ["trackingSegmentId": self.segmentId, "records": self.recover(self.folder!)]
                case "startRoom":
                    self.roomId = try self.uuid(args["roomId"]); self.lastPose = nil; self.lastFeatures = []
                    DispatchQueue.main.async { self.speech.stopSpeaking(at: .immediate) }
                case "setCaptureMode":
                    guard let mode = args["mode"] as? String, ["walkthrough3d", "panorama360"].contains(mode) else { throw CaptureError.invalid }
                    self.mode = mode; self.stationId = mode == "panorama360" ? try self.uuid(args["stationId"]) : ""
                    self.lastPose = nil; self.stationPose = nil; self.lastDirection = nil; self.lastFeatures = []
                    DispatchQueue.main.async { self.speech.stopSpeaking(at: .immediate) }
                case "pauseCapture", "finishRoom", "finishSession", "cancelSession", "dispose": self.pauseOnQueue("owner_pause")
                case "resumeCapture": throw CaptureError.unavailable // Resume explicitly starts a new segment.
                case "recoverSession": output = self.recover(try self.directory(args))
                case "coachPreview":
                    guard self.active, let buffer = self.coachBuffer,
                        self.coachSample["roomId"] as? String == self.roomId,
                        self.coachSample["trackingSegmentId"] as? String == self.segmentId,
                        self.coachSample["captureMode"] as? String == self.mode else { throw CaptureError.unavailable }
                    let image = CIImage(cvPixelBuffer: buffer)
                    let scale = min(1.0,768.0/max(image.extent.width,image.extent.height))
                    let reduced = image.transformed(by: CGAffineTransform(scaleX:scale,y:scale))
                    guard let bytes = self.ci.jpegRepresentation(of: reduced, colorSpace: CGColorSpaceCreateDeviceRGB(),
                        options:[kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption:0.65]) else { throw CaptureError.invalid }
                    var value = self.coachSample
                    value["jpeg"] = FlutterStandardTypedData(bytes:bytes)
                    value["ageMs"] = Int((ProcessInfo.processInfo.systemUptime-self.coachReceived)*1000)
                    output = value
                case "coachFrame":
                    let id = try self.uuid(args["frameId"])
                    guard let folder = self.folder, let source = CIImage(contentsOf: folder.appendingPathComponent(id + ".jpg")) else { throw CaptureError.invalid }
                    let scale = min(1, 768 / max(source.extent.width, source.extent.height))
                    let reduced = source.transformed(by: CGAffineTransform(scaleX: scale, y: scale))
                    guard let bytes = self.ci.jpegRepresentation(of: reduced, colorSpace: CGColorSpaceCreateDeviceRGB(), options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.65]) else { throw CaptureError.invalid }
                    output = FlutterStandardTypedData(bytes: bytes)
                case "stopSpeech": DispatchQueue.main.async { self.speech.stopSpeaking(at: .immediate) }
                case "speak":
                    guard let text = args["text"] as? String, text.count <= 300 else { throw CaptureError.invalid }
                    if self.active { DispatchQueue.main.async {
                        self.speech.stopSpeaking(at: .immediate)
                        let utterance = AVSpeechUtterance(string: text)
                        utterance.voice = AVSpeechSynthesisVoice(language: args["language"] as? String ?? "ar")
                        self.speech.speak(utterance)
                    } }
                default: DispatchQueue.main.async { result(FlutterMethodNotImplemented) }; return
                }
                DispatchQueue.main.async { result(output) }
            } catch { DispatchQueue.main.async { result(FlutterError(code: "CAPTURE_UNAVAILABLE", message: "Check camera permission, tracking and storage.", details: nil)) } }
        }
    }
    @objc private func background() { pause("background") }
    private func pause(_ reason: String) { queue.async { self.pauseOnQueue(reason) } }
    private func pauseOnQueue(_ reason: String) {
        active = false; coachBuffer = nil; coachSample = [:]; session.pause(); DispatchQueue.main.async { self.speech.stopSpeaking(at: .immediate) }
        emit("interruptionOccurred", ["reason": reason])
    }
    public func sessionWasInterrupted(_ session: ARSession) { pause("camera_interrupted") }
    public func session(_ session: ARSession, didFailWithError error: Error) { pause("tracking_failure") }
    public func session(_ session: ARSession, didUpdate frame: ARFrame) {
        guard active, frame.timestamp - lastTime >= 0.2 else { return }; lastTime = frame.timestamp
        guard case .normal = frame.camera.trackingState else {
            let hadTracking = lastPose != nil || measuredPose != nil
            lastPose = nil; lastFeatures = []; measuredPose = nil; measuredTime = 0; emit("trackingUpdated", ["trackingState": "lost"])
            if hadTracking { pauseOnQueue("tracking_lost") }
            DispatchQueue.main.async { self.speech.stopSpeaking(at: .immediate) }; return
        }
        guard ProcessInfo.processInfo.thermalState != .serious && ProcessInfo.processInfo.thermalState != .critical else { pauseOnQueue("thermal_pause"); return }
        let battery = UIDevice.current.batteryLevel
        if battery >= 0 && battery <= 0.10 && UIDevice.current.batteryState == .unplugged { pauseOnQueue("battery_low"); return }
        guard let folder = folder else { return }
        let capacity = (try? folder.resourceValues(forKeys: [.volumeAvailableCapacityForImportantUsageKey]))?.volumeAvailableCapacityForImportantUsage ?? 0
        guard capacity > 128 * 1024 * 1024, storedBytes < 512 * 1024 * 1024 else { pauseOnQueue("storage_insufficient"); return }
        let buffer = frame.capturedImage
        let width = CVPixelBufferGetWidth(buffer), height = CVPixelBufferGetHeight(buffer)
        let quality = measure(buffer)
        let pose = frame.camera.transform; let inverse = simd_inverse(pose); let k = frame.camera.intrinsics
        let position = SIMD3<Float>(pose.columns.3.x, pose.columns.3.y, pose.columns.3.z)
        func distance(_ other: simd_float4x4?) -> Float {
            guard let p = other?.columns.3 else { return 0 }; return simd_distance(position, SIMD3<Float>(p.x,p.y,p.z))
        }
        let elapsed = measuredTime == 0 ? 0 : frame.timestamp - measuredTime
        let speed = elapsed > 0 ? Double(distance(measuredPose)) / elapsed : 0
        let rotation: Double = measuredPose.map { old in
            guard elapsed > 0 else { return 0 }
            let dot = min(1, abs(simd_dot(simd_quatf(old).vector, simd_quatf(pose).vector)))
            return Double(2 * acos(dot)) / elapsed
        } ?? 0
        measuredPose = pose; measuredTime = frame.timestamp
        var features = Set<String>()
        if let cloud = frame.rawFeaturePoints {
            for (index, point) in cloud.points.enumerated() {
                let p = inverse * SIMD4<Float>(point.x, point.y, point.z, 1); let z = -p.z
                guard z > 0 else { continue }
                let u = k.columns.0.x*p.x/z+k.columns.2.x, v = -k.columns.1.y*p.y/z+k.columns.2.y
                if u >= 0 && u < Float(width) && v >= 0 && v < Float(height) { features.insert(String(cloud.identifiers[index])) }
                if features.count == 256 { break }
            }
        }
        let overlap = lastFeatures.isEmpty ? 1 : Double(features.intersection(lastFeatures).count) / Double(lastFeatures.count)
        let direction = -SIMD3<Float>(pose.columns.2.x,pose.columns.2.y,pose.columns.2.z)
        let angle = lastDirection.map { acos(max(-1,min(1,simd_dot($0,direction)))) } ?? Float.pi
        let drift = distance(stationPose), baseline = distance(lastPose)
        var issue = "NO_ACTION"
        if speed > 0.8 || rotation > 1.2 { issue = "HOLD_STEADY" }
        else if quality["darkFraction"]! > 0.65 || quality["clippedFraction"]! > 0.65 { issue = "IMPROVE_LIGHTING" }
        else if quality["sharpness"]! < 35 { issue = "HOLD_STEADY" }
        else if features.count < 12 { issue = "TRACKING_RECOVERY" }
        else if mode == "panorama360" && drift > 0.08 { issue = "KEEP_STATION_POSITION" }
        else if mode == "walkthrough3d" && lastPose != nil && overlap < 0.35 { issue = "overlap_insufficient" }
        var opticalPreview = pose; opticalPreview.columns.1 *= -1; opticalPreview.columns.2 *= -1
        CVPixelBufferLockBaseAddress(buffer,.readOnly)
        let lumaData = CVPixelBufferGetBaseAddressOfPlane(buffer,0)!.assumingMemoryBound(to:UInt8.self)
        let lumaStride = CVPixelBufferGetBytesPerRowOfPlane(buffer,0)
        let grid = (0..<64).map { Double(lumaData[($0/8*height/8)*lumaStride+($0%8*width/8)]) }
        CVPixelBufferUnlockBaseAddress(buffer,.readOnly)
        coachBuffer = buffer; coachReceived = ProcessInfo.processInfo.systemUptime
        coachSample = ["frameId":UUID().uuidString.lowercased(),"roomId":roomId,"trackingSegmentId":segmentId,
            "captureMode":mode,"stationId":stationId,
            "camera":["fx":k.columns.0.x,"fy":k.columns.1.y,"cx":k.columns.2.x,"cy":k.columns.2.y,"width":width,"height":height],
            "pose":(0..<16).map { Double(opticalPreview[$0%4][$0/4]) },"luma":grid]
        if viewportSize.width > 0 && viewportSize.height > 0 {
            let display = frame.displayTransform(for: viewportOrientation, viewportSize: viewportSize)
            coachSample["imageToViewport"] = [display.a,display.c,display.tx,display.b,display.d,display.ty].map { Double($0) }
        }
        emit("coachObservation",coachSample)
        emit("qualityUpdated", ["trackingState": "tracking", "issue": issue, "quality": quality,
                                "translationMeters": baseline, "stationDriftMeters": drift, "featureOverlap": overlap, "featureCount": features.count])
        guard issue == "NO_ACTION", lastPose == nil || (mode == "walkthrough3d" ? baseline >= 0.12 : angle >= 0.20) else { return }
        do {
            guard let bytes = ci.jpegRepresentation(of: CIImage(cvPixelBuffer: buffer), colorSpace: CGColorSpaceCreateDeviceRGB(),
                options: [kCGImageDestinationLossyCompressionQuality as CIImageRepresentationOption: 0.95]) else { throw CaptureError.invalid }
            let id = UUID().uuidString.lowercased()
            var optical = pose; optical.columns.1 *= -1; optical.columns.2 *= -1
            let matrix = (0..<16).map { Double(optical[$0 % 4][$0 / 4]) }
            var metadata: [String: Any] = ["schemaVersion": 1,"frameId": id,"roomId": roomId,"trackingSegmentId": segmentId,"coordinateFrameId": segmentId,
                "captureMode": mode,"timestampMonotonicNs": String(UInt64(frame.timestamp*1e9)),"depth": NSNull(),
                "image": ["width":width,"height":height,"sha256":hash(bytes),"orientationApplied":"sensor_native"],
                "camera": ["calibrationId":"arkit-\(width)x\(height)","model":"pinhole","fx":k.columns.0.x,"fy":k.columns.1.y,
                           "cx":k.columns.2.x,"cy":k.columns.2.y,"physicalLensId":"arkit-world-back","distortionHandling":"sdk_intrinsics_unverified"],
                "pose": ["convention":"T_world_camera_optical_row_major","matrix":matrix,"trackingState":"tracking","source":"arkit","mapRevision":0],
                "quality": quality.mapValues { $0 as Any }.merging(["accepted":true,"policyVersion":"rgb-tracking-v1","syncOffsetMs":0.0,"featureIds":Array(features)]) { _,new in new }]
            if mode == "panorama360" { metadata["stationId"] = stationId }
            let json = try JSONSerialization.data(withJSONObject: metadata, options: [.sortedKeys])
            try atomic(bytes, folder.appendingPathComponent(id + ".jpg"))
            try atomic(json, folder.appendingPathComponent(id + ".json"))
            storedBytes += Int64(bytes.count)
            lastPose = pose; lastFeatures = features; lastDirection = direction
            if mode == "panorama360" && stationPose == nil { stationPose = pose }
            emit("keyframePersisted", ["path":folder.appendingPathComponent(id + ".jpg").path,"metadata":String(data:json,encoding:.utf8)!])
        } catch { pauseOnQueue("storage_failure") }
    }
    private func measure(_ buffer: CVPixelBuffer) -> [String: Double] {
        CVPixelBufferLockBaseAddress(buffer,.readOnly); defer { CVPixelBufferUnlockBaseAddress(buffer,.readOnly) }
        let width = CVPixelBufferGetWidthOfPlane(buffer,0), height = CVPixelBufferGetHeightOfPlane(buffer,0), stride = CVPixelBufferGetBytesPerRowOfPlane(buffer,0)
        let data = CVPixelBufferGetBaseAddressOfPlane(buffer,0)!.assumingMemoryBound(to: UInt8.self)
        let pixels = (0..<19200).map { Double(data[($0/160*height/120)*stride+($0%160*width/160)]) }
        var sum=0.0, square=0.0, count=0.0
        for y in 1..<119 { for x in 1..<159 { let i=y*160+x; let lap=pixels[i-1]+pixels[i+1]+pixels[i-160]+pixels[i+160]-4*pixels[i];sum+=lap;square+=lap*lap;count+=1 } }
        return ["sharpness":square/count-pow(sum/count,2),"darkFraction":Double(pixels.filter{$0<20}.count)/19200,"clippedFraction":Double(pixels.filter{$0>245}.count)/19200]
    }
    private func hash(_ data: Data) -> String { SHA256.hash(data:data).map{String(format:"%02x",$0)}.joined() }
    private func atomic(_ bytes: Data, _ target: URL) throws {
        let temp=target.appendingPathExtension("pending")
        try bytes.write(to:temp,options:[.completeFileProtectionUntilFirstUserAuthentication])
        let handle=try FileHandle(forWritingTo:temp);try handle.synchronize();try handle.close()
        try FileManager.default.moveItem(at:temp,to:target)
        let descriptor = Darwin.open(target.deletingLastPathComponent().path, O_RDONLY)
        guard descriptor >= 0 else { throw CaptureError.invalid }
        defer { Darwin.close(descriptor) }
        guard Darwin.fsync(descriptor) == 0 else { throw CaptureError.invalid }
    }
    private func recover(_ folder: URL) -> [[String: Any]] {
        (try? FileManager.default.contentsOfDirectory(at:folder,includingPropertiesForKeys:nil))?.filter{$0.pathExtension=="json"}.compactMap { url in
            guard let json=try? Data(contentsOf:url),let metadata=try? JSONSerialization.jsonObject(with:json) as? [String:Any],
                  let id=metadata["frameId"] as? String, UUID(uuidString:id) != nil,
                  let image=metadata["image"] as? [String:Any],let bytes=try? Data(contentsOf:folder.appendingPathComponent(id+".jpg")),hash(bytes)==image["sha256"] as? String else { return nil }
            return ["path":folder.appendingPathComponent(id+".jpg").path,"metadata":String(data:json,encoding:.utf8)!]
        } ?? []
    }
    fileprivate func preview() -> ARSCNView {
        let view=CapturePreviewView();view.session=session
        view.viewportChanged = { [weak self] size, orientation in
            self?.queue.async { [weak self] in self?.viewportSize=size;self?.viewportOrientation=orientation }
        }
        session.delegate=self;session.delegateQueue=queue
        return view
    }
    deinit { session.pause(); NotificationCenter.default.removeObserver(self) }
}
private final class CapturePreviewView: ARSCNView {
    var viewportChanged: ((CGSize, UIInterfaceOrientation) -> Void)?
    override func layoutSubviews() {
        super.layoutSubviews()
        viewportChanged?(bounds.size, window?.windowScene?.interfaceOrientation ?? .portrait)
    }
    override func didMoveToWindow() {
        super.didMoveToWindow()
        if window == nil { viewportChanged?(.zero, .portrait) }
        else { setNeedsLayout() }
    }
}
private enum CaptureError: Error { case invalid, unavailable }
private final class CaptureViewFactory: NSObject, FlutterPlatformViewFactory {
    let plugin: PropertyCapturePlugin
    init(_ plugin: PropertyCapturePlugin) { self.plugin=plugin }
    func create(withFrame frame:CGRect,viewIdentifier viewId:Int64,arguments args:Any?) -> FlutterPlatformView { CaptureView(plugin.preview()) }
}
private final class CaptureView: NSObject, FlutterPlatformView {
    let preview: ARSCNView
    init(_ preview: ARSCNView) { self.preview=preview }
    func view() -> UIView { preview }
}
