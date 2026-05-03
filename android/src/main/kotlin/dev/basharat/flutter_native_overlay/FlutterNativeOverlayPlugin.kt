package dev.basharat.flutter_native_overlay

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.graphics.PixelFormat
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** FlutterNativeOverlayPlugin */
class FlutterNativeOverlayPlugin : FlutterPlugin, MethodCallHandler, ActivityAware, EventChannel.StreamHandler {
    private lateinit var channel: MethodChannel
    private lateinit var eventChannel: EventChannel
    private var context: Context? = null
    private var activity: Activity? = null
    
    private var overlayManager: NativeOverlayManager? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_native_overlay")
        channel.setMethodCallHandler(this)
        
        eventChannel = EventChannel(flutterPluginBinding.binaryMessenger, "flutter_native_overlay_events")
        eventChannel.setStreamHandler(this)
        
        overlayManager = NativeOverlayManager(context!!)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "checkOverlayPermission" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    result.success(Settings.canDrawOverlays(context))
                } else {
                    result.success(true)
                }
            }
            "requestOverlayPermission" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    if (!Settings.canDrawOverlays(context)) {
                        val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:${context?.packageName}"))
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        context?.startActivity(intent)
                        result.success(false)
                    } else {
                        result.success(true)
                    }
                } else {
                    result.success(true)
                }
            }
            "showOverlay" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(context)) {
                    result.error("PERMISSION_DENIED", "Overlay permission not granted", null)
                    return
                }
                
                val title = call.argument<String>("title")
                val content = call.argument<String>("content")
                val buttonText = call.argument<String>("buttonText")
                val customImageBytes = call.argument<ByteArray>("customImageBytes")
                val backgroundColor = call.argument<Number>("backgroundColor")?.toInt() ?: android.graphics.Color.parseColor("#EE121212")
                val titleColor = call.argument<Number>("titleColor")?.toInt() ?: android.graphics.Color.WHITE
                val textColor = call.argument<Number>("textColor")?.toInt() ?: android.graphics.Color.WHITE
                val buttonBackgroundColor = call.argument<Number>("buttonBackgroundColor")?.toInt() ?: android.graphics.Color.DKGRAY
                val buttonTextColor = call.argument<Number>("buttonTextColor")?.toInt() ?: android.graphics.Color.WHITE
                val borderRadius = call.argument<Double>("borderRadius")?.toFloat() ?: 16f
                val position = call.argument<String>("position") ?: "top"
                val xOffset = call.argument<Number>("xOffset")?.toInt() ?: 0
                val yOffset = call.argument<Number>("yOffset")?.toInt() ?: 100
                val showButton = call.argument<Boolean>("showButton") ?: false
                val shape = call.argument<String>("shape") ?: "rounded"
                val width = call.argument<Double>("width")?.toFloat()
                val height = call.argument<Double>("height")?.toFloat()
                val titleFontSize = call.argument<Double>("titleFontSize")?.toFloat() ?: 18f
                val contentFontSize = call.argument<Double>("contentFontSize")?.toFloat() ?: 14f
                val buttonFontSize = call.argument<Double>("buttonFontSize")?.toFloat() ?: 14f
                 val avatarBytes = call.argument<ByteArray>("avatarBytes")
                 val avatarSize = call.argument<Double>("avatarSize")?.toFloat() ?: 48f
                 val avatarBorderRadius = call.argument<Double>("avatarBorderRadius")?.toFloat() ?: 24f
                val paddingLeft = call.argument<Double>("paddingLeft")?.toFloat() ?: 16f
                val paddingTop = call.argument<Double>("paddingTop")?.toFloat() ?: 16f
                val paddingRight = call.argument<Double>("paddingRight")?.toFloat() ?: 16f
                 val paddingBottom = call.argument<Double>("paddingBottom")?.toFloat() ?: 16f
                 val isDraggable = call.argument<Boolean>("isDraggable") ?: true
                 
                 val durationMs = call.argument<Number>("durationMs")?.toLong()
                 val showProgressBar = call.argument<Boolean>("showProgressBar") ?: true
                 val progressBarColor = call.argument<Number>("progressBarColor")?.toInt() ?: android.graphics.Color.GREEN
                 val progressBarHeight = call.argument<Double>("progressBarHeight")?.toFloat() ?: 4f
                 
                 overlayManager?.showOverlay(
                     title, 
                     content, 
                     buttonText, 
                     customImageBytes,
                     backgroundColor, 
                     titleColor, 
                     textColor, 
                     buttonBackgroundColor, 
                     buttonTextColor, 
                     borderRadius, 
                     position, 
                     xOffset, 
                     yOffset,
                     showButton,
                     shape,
                     width,
                     height,
                     titleFontSize,
                     contentFontSize,
                     buttonFontSize,
                     avatarBytes,
                     avatarSize,
                     avatarBorderRadius,
                     paddingLeft,
                     paddingTop,
                     paddingRight,
                     paddingBottom,
                     isDraggable,
                     durationMs,
                     showProgressBar,
                     progressBarColor,
                     progressBarHeight
                 )
                result.success(true)
            }
            "hideOverlay" -> {
                overlayManager?.hideOverlay()
                result.success(true)
            }
            "getNativePadding" -> {
                val insetsMap = mutableMapOf<String, Double>()
                if (activity != null) {
                    val insets = ViewCompat.getRootWindowInsets(activity!!.window.decorView)
                    if (insets != null) {
                        val systemBars = insets.getInsets(WindowInsetsCompat.Type.systemBars() or WindowInsetsCompat.Type.displayCutout())
                        val density = context?.resources?.displayMetrics?.density ?: 1f
                        insetsMap["top"] = (systemBars.top / density).toDouble()
                        insetsMap["bottom"] = (systemBars.bottom / density).toDouble()
                        insetsMap["left"] = (systemBars.left / density).toDouble()
                        insetsMap["right"] = (systemBars.right / density).toDouble()
                    } else {
                        insetsMap["top"] = 0.0
                        insetsMap["bottom"] = 0.0
                        insetsMap["left"] = 0.0
                        insetsMap["right"] = 0.0
                    }
                }
                result.success(insetsMap)
            }
            else -> {
                result.notImplemented()
            }
        }
    }

    // --- EventChannel.StreamHandler Implementation ---
    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        overlayManager?.eventSink = events
    }

    override fun onCancel(arguments: Any?) {
        overlayManager?.eventSink = null
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
        eventChannel.setStreamHandler(null)
        context = null
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivityForConfigChanges() {
        activity = null
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        activity = binding.activity
    }

    override fun onDetachedFromActivity() {
        activity = null
    }
}
