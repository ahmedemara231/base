package com.sokoun.capture

import android.Manifest
import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.pm.PackageManager
import android.opengl.GLSurfaceView
import android.os.Bundle
import android.os.BatteryManager
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.os.StatFs
import android.speech.tts.TextToSpeech
import android.view.View
import com.google.ar.core.*
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.*
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.util.UUID
import java.util.Locale
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import javax.microedition.khronos.egl.EGLConfig
import javax.microedition.khronos.opengles.GL10
import kotlin.math.*

class PropertyCapturePlugin : FlutterPlugin, ActivityAware, MethodChannel.MethodCallHandler,
    EventChannel.StreamHandler, PluginRegistry.RequestPermissionsResultListener,
    Application.ActivityLifecycleCallbacks {
    private lateinit var context: Context
    private var activity: Activity? = null
    private var binding: ActivityPluginBinding? = null
    private var sink: EventChannel.EventSink? = null
    private val main = Handler(Looper.getMainLooper())
    private val encoder = Executors.newSingleThreadExecutor()
    private val busy = AtomicBoolean(false)
    private var view: CaptureView? = null
    private var ar: Session? = null
    private var permissionResult: MethodChannel.Result? = null
    private var tts: TextToSpeech? = null
    private var speechReady = false
    @Volatile private var accepting = false
    private var sessionId = ""; private var roomId = ""; private var segmentId = ""
    private var mode = "walkthrough3d"; private var stationId = ""
    private var directory: File? = null
    private var lastTime = 0L; private var lastPose: Pose? = null
    private var lastFeatures = emptySet<String>(); private var stationPose: Pose? = null
    private var lastDirection: FloatArray? = null
    private var measuredPose: Pose? = null
    private var measuredTime = 0L
    @Volatile private var storedBytes = 0L
    private val sessionBudget = 512L * 1024 * 1024
    private data class CoachPreview(val pixels: ByteArray, val width: Int, val height: Int,
        val received: Long, val epoch: Long, val metadata: Map<String, Any>)
    @Volatile private var coachPreview: CoachPreview? = null
    private var sequence = 0L
    @Volatile private var epoch = 0L

    override fun onAttachedToEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        context = binding.applicationContext
        MethodChannel(binding.binaryMessenger, "sokoun/property_capture").setMethodCallHandler(this)
        EventChannel(binding.binaryMessenger, "sokoun/property_capture/events").setStreamHandler(this)
        binding.platformViewRegistry.registerViewFactory("sokoun/property_capture/preview", object: PlatformViewFactory(StandardMessageCodec.INSTANCE) {
            override fun create(context: Context, id: Int, args: Any?): PlatformView {
                check(view == null) { "Only one capture camera owner is permitted" }
                return CaptureView(context).also { view = it }
            }
        })
        tts = TextToSpeech(context) { speechReady = it == TextToSpeech.SUCCESS }
    }
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) { sink = events }
    override fun onCancel(arguments: Any?) { sink = null; pause("listener_detached") }
    private fun emit(type: String, values: Map<String, Any?> = emptyMap()) {
        val event = mapOf("type" to type, "sessionId" to sessionId, "roomId" to roomId,
            "trackingSegmentId" to segmentId, "captureMode" to mode,
            "policyVersion" to "rgb-tracking-v1", "sequence" to (++sequence).toString(),
            "monotonicNs" to android.os.SystemClock.elapsedRealtimeNanos().toString()) + values
        main.post { sink?.success(event) }
    }
    private fun capabilities(availability: ArCoreApk.Availability): Map<String, Any> {
        val permission = context.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
        val supported = availability.isSupported
        return mapOf("schemaVersion" to 1, "platform" to "android", "cameraAvailable" to context.packageManager.hasSystemFeature(PackageManager.FEATURE_CAMERA_ANY),
            "cameraPermissionGranted" to permission, "worldTrackingSupported" to supported,
            "worldTrackingReady" to (ar != null && accepting), "serviceState" to availability.name,
            "depthSupported" to (ar?.isDepthModeSupported(Config.DepthMode.AUTOMATIC) ?: false),
            "depthSupportKnown" to (ar != null),
            "depthEnabled" to false, "meshReconstructionSupported" to false, "roomPlanSupported" to false,
            "microphonePermissionGranted" to false, "captureProfileId" to "rgb-tracking-v1",
            "supportedModes" to if(supported) listOf("walkthrough3d","panorama360") else emptyList<String>(),
            "limitations" to listOf("rgb_only", "release_validation_pending"),
            "freeBytes" to StatFs(context.filesDir.path).availableBytes)
    }
    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        try {
            when(call.method) {
                "getCapabilities" -> ArCoreApk.getInstance().checkAvailabilityAsync(context) {
                    availability -> main.post { result.success(capabilities(availability)) }
                }
                "requestCameraPermission" -> {
                    val host = activity ?: error("Activity unavailable")
                    if(context.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) result.success(true)
                    else { check(permissionResult == null); permissionResult=result; host.requestPermissions(arrayOf(Manifest.permission.CAMERA), 7361) }
                }
                "startSession" -> {
                    check(!accepting && !busy.get())
                    val host = activity ?: error("Activity unavailable")
                    check(context.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) { "CAMERA_PERMISSION_REQUIRED" }
                    check(ArCoreApk.getInstance().requestInstall(host, true) == ArCoreApk.InstallStatus.INSTALLED) { "AR_SERVICE_INSTALL_REQUIRED" }
                    val scope = call.argument<String>("scope") ?: ""
                    check(scope.matches(Regex("[a-f0-9]{64}")))
                    sessionId = uuid(call.argument<String>("sessionId")); roomId=uuid(call.argument<String>("roomId"))
                    segmentId = UUID.randomUUID().toString()
                    directory = File(context.noBackupFilesDir, "property_captures/$scope/$sessionId").apply { mkdirs() }
                    storedBytes = directory!!.listFiles()?.filter { it.extension == "jpg" }?.sumOf { it.length() } ?: 0L
                    measuredPose=null; measuredTime=0
                    epoch++; ar?.close()
                    val active = Session(host)
                    val configs = active.getSupportedCameraConfigs(CameraConfigFilter(active))
                    configs.maxByOrNull { it.imageSize.width * it.imageSize.height }?.let { active.cameraConfig=it }
                    active.configure(Config(active).apply { depthMode=Config.DepthMode.DISABLED; focusMode=Config.FocusMode.AUTO; updateMode=Config.UpdateMode.LATEST_CAMERA_IMAGE })
                    ar = active; mode="walkthrough3d"; stationId=""; lastPose=null; lastTime=0
                    lastFeatures=emptySet(); accepting=true
                    active.resume(); view?.surface?.onResume()
                    result.success(mapOf("trackingSegmentId" to segmentId, "records" to CaptureFiles.recover(directory!!)))
                }
                "startRoom" -> { epoch++; roomId=uuid(call.argument<String>("roomId")); lastPose=null; lastFeatures=emptySet(); stopSpeech(); result.success(null) }
                "setCaptureMode" -> {
                    val next = call.argument<String>("mode")
                    check(next in listOf("walkthrough3d","panorama360"))
                    epoch++; mode=next!!; stationId=if(mode=="panorama360") uuid(call.argument<String>("stationId")) else ""
                    lastPose=null; stationPose=null; lastDirection=null; lastFeatures=emptySet(); stopSpeech(); result.success(null)
                }
                "pauseCapture", "finishRoom", "finishSession" -> { pause("owner_pause"); result.success(null) }
                "resumeCapture" -> { result.error("TRACKING_RESET_REQUIRED", "Start a new segment to resume safely.", null) }
                "recoverSession" -> {
                    val scope=call.argument<String>("scope") ?: ""; check(scope.matches(Regex("[a-f0-9]{64}")))
                    val id=uuid(call.argument<String>("sessionId"))
                    result.success(CaptureFiles.recover(File(context.noBackupFilesDir,"property_captures/$scope/$id")))
                }
                "speak" -> {
                    val text=call.argument<String>("text") ?: ""; check(text.length<=300)
                    if(accepting && speechReady) { tts?.language=Locale.forLanguageTag(call.argument<String>("language") ?: "ar"); tts?.speak(text,TextToSpeech.QUEUE_FLUSH,null,"capture") }; result.success(null)
                }
                "stopSpeech" -> { stopSpeech(); result.success(null) }
                "coachPreview" -> {
                    val sample = coachPreview ?: error("No current preview")
                    check(accepting && sample.epoch == epoch)
                    encoder.execute {
                        try {
                            val encoded = java.io.ByteArrayOutputStream()
                            android.graphics.YuvImage(sample.pixels, android.graphics.ImageFormat.NV21, sample.width, sample.height, null)
                                .compressToJpeg(android.graphics.Rect(0,0,sample.width,sample.height),75,encoded)
                            val bitmap = android.graphics.BitmapFactory.decodeByteArray(encoded.toByteArray(),0,encoded.size())
                            val scale = min(1.0,768.0/max(bitmap.width,bitmap.height))
                            val reduced = android.graphics.Bitmap.createScaledBitmap(bitmap,(bitmap.width*scale).toInt(),(bitmap.height*scale).toInt(),true)
                            val bytes = java.io.ByteArrayOutputStream(); reduced.compress(android.graphics.Bitmap.CompressFormat.JPEG,65,bytes)
                            if(reduced!==bitmap) reduced.recycle(); bitmap.recycle()
                            main.post {
                                if(accepting && sample.epoch == epoch) result.success(sample.metadata + mapOf("jpeg" to bytes.toByteArray(),
                                    "ageMs" to ((android.os.SystemClock.elapsedRealtimeNanos()-sample.received)/1_000_000)))
                                else result.success(null)
                            }
                        } catch(_: Exception) { main.post { result.error("CAPTURE_UNAVAILABLE","Preview unavailable",null) } }
                    }
                }
                "coachFrame" -> {
                    val id=uuid(call.argument<String>("frameId")); val file=File(directory ?: error("No capture"), "$id.jpg")
                    val bitmap=android.graphics.BitmapFactory.decodeFile(file.path) ?: error("Missing frame")
                    val scale=min(1.0,768.0/max(bitmap.width,bitmap.height))
                    val reduced=android.graphics.Bitmap.createScaledBitmap(bitmap,(bitmap.width*scale).toInt(),(bitmap.height*scale).toInt(),true)
                    val bytes=java.io.ByteArrayOutputStream(); reduced.compress(android.graphics.Bitmap.CompressFormat.JPEG,65,bytes)
                    if(reduced!==bitmap) reduced.recycle(); bitmap.recycle(); result.success(bytes.toByteArray())
                }
                "dispose", "cancelSession" -> { pause("closed"); ar?.close(); ar=null; result.success(null) }
                else -> result.notImplemented()
            }
        } catch (_: Exception) { result.error("CAPTURE_UNAVAILABLE", "Camera capture could not start. Check permission, tracking services and storage.", null) }
    }
    private fun uuid(value: String?) = UUID.fromString(value).toString()
    private fun stopSpeech() { tts?.stop() }
    private fun pause(reason: String) {
        accepting=false; epoch++; coachPreview=null; stopSpeech(); ar?.pause()
        emit("interruptionOccurred", mapOf("reason" to reason))
    }
    private fun inspect(frame: Frame) {
        val receivedNanos = android.os.SystemClock.elapsedRealtimeNanos()
        if(!accepting || busy.get() || frame.timestamp-lastTime < 200_000_000L) return
        lastTime=frame.timestamp
        val camera=frame.camera
        if(camera.trackingState != TrackingState.TRACKING) {
            val hadTracking = lastPose != null || measuredPose != null
            lastPose=null; lastFeatures=emptySet(); measuredPose=null; measuredTime=0; stopSpeech()
            emit("trackingUpdated", mapOf("trackingState" to "lost", "reason" to camera.trackingFailureReason.name))
            if(hadTracking) { accepting=false; epoch++; main.post { pause("tracking_lost") } }
            return
        }
        if(android.os.Build.VERSION.SDK_INT >= 29 && (context.getSystemService(Context.POWER_SERVICE) as PowerManager).currentThermalStatus >= PowerManager.THERMAL_STATUS_SEVERE) {
            main.post { pause("thermal_pause") }; return
        }
        val battery = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val charge = battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
        if(charge in 0..10 && !battery.isCharging) { main.post { pause("battery_low") }; return }
        if(storedBytes >= sessionBudget || StatFs(context.filesDir.path).availableBytes < 128L*1024*1024) { main.post { pause("storage_insufficient") }; return }
        try {
            frame.acquireCameraImage().use { image ->
                val offset=abs(image.timestamp-frame.timestamp)/1e6
                val pixels=CaptureFiles.nv21(image); val quality=CaptureFiles.quality(pixels,image.width,image.height)
                val pose=camera.pose
                val elapsed=if(measuredTime==0L) 0.0 else (frame.timestamp-measuredTime)/1e9
                val speed=if(elapsed>0 && measuredPose!=null) sqrt((0..2).sumOf { (pose.translation[it]-measuredPose!!.translation[it]).toDouble().pow(2) })/elapsed else 0.0
                val rotation=if(elapsed>0 && measuredPose!=null) {
                    val dot=abs((0..3).sumOf { (pose.rotationQuaternion[it]*measuredPose!!.rotationQuaternion[it]).toDouble() }).coerceIn(0.0,1.0)
                    2*acos(dot)/elapsed
                } else 0.0
                measuredPose=pose; measuredTime=frame.timestamp
                val features=mutableSetOf<String>()
                frame.acquirePointCloud().use { cloud ->
                    val ids=cloud.ids; val points=cloud.points
                    val inv=pose.inverse(); val intr=camera.imageIntrinsics; val f=intr.focalLength; val c=intr.principalPoint
                    if(ids!=null) while(ids.hasRemaining() && points.remaining()>=4 && features.size<256) {
                        val id=ids.get(); val point=floatArrayOf(points.get(),points.get(),points.get()); val confidence=points.get()
                        val p=inv.transformPoint(point); val z=-p[2]
                        val u=if(z>0) f[0]*p[0]/z+c[0] else -1f; val v=if(z>0) -f[1]*p[1]/z+c[1] else -1f
                        if(confidence>=.5 && z>0 && u>=0 && u<image.width && v>=0 && v<image.height) features.add(id.toString())
                    }
                }
                val previous=lastPose
                val distance=if(previous==null) 0.0 else sqrt((0..2).sumOf { (pose.translation[it]-previous.translation[it]).toDouble().pow(2) })
                val overlap=if(lastFeatures.isEmpty()) 1.0 else features.intersect(lastFeatures).size.toDouble()/lastFeatures.size
                val position=stationPose
                val drift=if(position==null) 0.0 else sqrt((0..2).sumOf { (pose.translation[it]-position.translation[it]).toDouble().pow(2) })
                val direction=pose.getTransformedAxis(2,-1f)
                val angle=lastDirection?.let { acos((0..2).sumOf { i -> (it[i]*direction[i]).toDouble() }.coerceIn(-1.0,1.0)) } ?: PI
                val issue=when {
                    offset>5 -> "synchronization_invalid"
                    speed>.8 || rotation>1.2 -> "HOLD_STEADY"
                    quality.getValue("darkFraction")>.65 || quality.getValue("clippedFraction")>.65 -> "IMPROVE_LIGHTING"
                    quality.getValue("sharpness")<35 -> "HOLD_STEADY"
                    features.size<12 -> "TRACKING_RECOVERY"
                    mode=="panorama360" && drift>.08 -> "KEEP_STATION_POSITION"
                    mode=="walkthrough3d" && previous!=null && overlap<.35 -> "overlap_insufficient"
                    else -> "NO_ACTION"
                }
                val sampleMatrix = FloatArray(16); pose.toMatrix(sampleMatrix,0)
                val viewport = FloatArray(6)
                frame.transformCoordinates2d(Coordinates2d.IMAGE_PIXELS,
                    floatArrayOf(0f,0f,image.width.toFloat(),0f,0f,image.height.toFloat()),
                    Coordinates2d.VIEW_NORMALIZED,viewport)
                val sampleIntrinsics = camera.imageIntrinsics
                val sampleInfo = mapOf<String,Any>("frameId" to UUID.randomUUID().toString(), "roomId" to roomId,
                    "trackingSegmentId" to segmentId,"captureMode" to mode,
                    "stationId" to stationId,
                    "camera" to mapOf("fx" to sampleIntrinsics.focalLength[0].toDouble(), "fy" to sampleIntrinsics.focalLength[1].toDouble(),
                        "cx" to sampleIntrinsics.principalPoint[0].toDouble(), "cy" to sampleIntrinsics.principalPoint[1].toDouble(),
                        "width" to image.width,"height" to image.height),
                    "imageToViewport" to listOf(viewport[2]-viewport[0],viewport[4]-viewport[0],viewport[0],
                        viewport[3]-viewport[1],viewport[5]-viewport[1],viewport[1]).map { it.toDouble() },
                    "pose" to (0..15).map { i -> sampleMatrix[(i%4)*4+i/4].toDouble()*(if(i%4==1 || i%4==2) -1 else 1) },
                    "luma" to (0..63).map { i -> (pixels[((i/8)*image.height/8)*image.width+(i%8)*image.width/8].toInt() and 255).toDouble() })
                coachPreview = CoachPreview(pixels,image.width,image.height,receivedNanos,epoch,sampleInfo)
                emit("coachObservation", sampleInfo)
                emit("qualityUpdated", mapOf("trackingState" to "tracking", "issue" to issue,
                    "quality" to quality, "translationMeters" to distance, "stationDriftMeters" to drift,
                    "featureOverlap" to overlap, "featureCount" to features.size))
                if(issue!="NO_ACTION" || (previous!=null && if(mode=="walkthrough3d") distance<.12 else angle<.20)) return
                if(!busy.compareAndSet(false,true)) return
                val intr=camera.imageIntrinsics; val f=intr.focalLength; val c=intr.principalPoint
                val source=FloatArray(16); pose.toMatrix(source,0)
                val matrix=(0..15).map { index -> source[(index%4)*4+index/4].toDouble() * (if(index%4==1 || index%4==2) -1 else 1) }
                val metadata=JSONObject(mapOf("schemaVersion" to 1, "frameId" to UUID.randomUUID().toString(), "roomId" to roomId,
                    "trackingSegmentId" to segmentId, "coordinateFrameId" to segmentId, "captureMode" to mode,
                    "timestampMonotonicNs" to image.timestamp.toString(),
                    "image" to mapOf("width" to image.width,"height" to image.height,"orientationApplied" to "sensor_native","sha256" to ""),
                    "camera" to mapOf("calibrationId" to "arcore-${image.width}x${image.height}-${ar?.cameraConfig?.cameraId}","model" to "pinhole",
                        "fx" to f[0],"fy" to f[1],"cx" to c[0],"cy" to c[1],"physicalLensId" to (ar?.cameraConfig?.cameraId ?: "unknown"),"distortionHandling" to "sdk_intrinsics_unverified"),
                    "pose" to mapOf("convention" to "T_world_camera_optical_row_major","matrix" to matrix,"trackingState" to "tracking","source" to "arcore","mapRevision" to 0),
                    "quality" to (quality + mapOf("accepted" to true,"policyVersion" to "rgb-tracking-v1","syncOffsetMs" to offset,"featureIds" to features.toList()))))
                metadata.put("depth",JSONObject.NULL)
                if(mode=="panorama360") metadata.put("stationId",stationId)
                val width=image.width; val height=image.height; val folder=directory!!; val captureEpoch=epoch
                encoder.execute {
                    try {
                        val result=CaptureFiles.persist(folder,pixels,width,height,metadata)
                        storedBytes += File(folder, metadata.getString("frameId") + ".jpg").length()
                        // Selection history advances only after image AND metadata commit.
                        if(captureEpoch==epoch) {
                            lastPose=pose; lastFeatures=features; lastDirection=direction
                            if(metadata.getString("captureMode")=="panorama360" && stationPose==null) stationPose=pose
                        }
                        emit("keyframePersisted",result)
                    } catch(_: Exception) { main.post { pause("storage_failure") } }
                    finally { busy.set(false) }
                }
            }
        } catch (_: com.google.ar.core.exceptions.NotYetAvailableException) { }
    }
    private inner class CaptureView(context: Context): PlatformView, GLSurfaceView.Renderer {
        val surface=GLSurfaceView(context); val background=CameraBackground()
        init { surface.setEGLContextClientVersion(2); surface.preserveEGLContextOnPause=true; surface.setRenderer(this) }
        override fun getView(): View = surface
        override fun dispose() { pause("preview_closed"); surface.onPause(); if(this@PropertyCapturePlugin.view===this) this@PropertyCapturePlugin.view=null }
        override fun onSurfaceCreated(gl: GL10?, config: EGLConfig?) { background.create() }
        override fun onSurfaceChanged(gl: GL10?, width: Int, height: Int) { android.opengl.GLES20.glViewport(0,0,width,height) }
        override fun onDrawFrame(gl: GL10?) {
            if(!accepting) return
            try {
                val session=ar ?: return
                session.setDisplayGeometry(activity?.windowManager?.defaultDisplay?.rotation ?: 0,surface.width,surface.height)
                session.setCameraTextureName(background.texture)
                val frame=session.update(); background.draw(frame); inspect(frame)
            } catch(_: Exception) { main.post { pause("camera_interrupted") } }
        }
    }
    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray): Boolean {
        if(code!=7361) return false
        permissionResult?.success(results.isNotEmpty() && results[0]==PackageManager.PERMISSION_GRANTED); permissionResult=null; return true
    }
    override fun onAttachedToActivity(binding: ActivityPluginBinding) { this.binding=binding; activity=binding.activity; binding.addRequestPermissionsResultListener(this); activity?.application?.registerActivityLifecycleCallbacks(this) }
    override fun onDetachedFromActivity() { pause("activity_detached"); binding?.removeRequestPermissionsResultListener(this); activity?.application?.unregisterActivityLifecycleCallbacks(this); activity=null; binding=null }
    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()
    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) = onAttachedToActivity(binding)
    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) { accepting=false; ar?.close(); ar=null; encoder.shutdown(); tts?.shutdown() }
    override fun onActivityPaused(activity: Activity) { if(activity===this.activity) pause("background") }
    override fun onActivityResumed(activity: Activity) { }
    override fun onActivityCreated(activity: Activity, bundle: Bundle?) { }
    override fun onActivityStarted(activity: Activity) { }
    override fun onActivityStopped(activity: Activity) { }
    override fun onActivitySaveInstanceState(activity: Activity, bundle: Bundle) { }
    override fun onActivityDestroyed(activity: Activity) { }
}
