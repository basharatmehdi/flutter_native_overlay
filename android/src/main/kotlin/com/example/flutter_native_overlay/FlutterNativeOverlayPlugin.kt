package com.example.flutter_native_overlay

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
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** FlutterNativeOverlayPlugin */
class FlutterNativeOverlayPlugin : FlutterPlugin, MethodCallHandler, ActivityAware {
    private lateinit var channel: MethodChannel
    private var context: Context? = null
    private var activity: Activity? = null
    
    private var windowManager: WindowManager? = null
    private var overlayView: View? = null

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        context = flutterPluginBinding.applicationContext
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "flutter_native_overlay")
        channel.setMethodCallHandler(this)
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
                
                val title = call.argument<String>("title") ?: "Title"
                val content = call.argument<String>("content") ?: "Content"
                
                showNativeOverlay(title, content)
                result.success(true)
            }
            "hideOverlay" -> {
                hideNativeOverlay()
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
    
    private fun showNativeOverlay(title: String, content: String) {
        if (context == null) return
        
        hideNativeOverlay()
        
        windowManager = context?.getSystemService(Context.WINDOW_SERVICE) as WindowManager?
        
        // Very basic programmatic overlay to avoid needing XML layouts in the plugin initially
        val view = android.widget.LinearLayout(context).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            setBackgroundColor(android.graphics.Color.parseColor("#EE000000"))
            setPadding(32, 32, 32, 32)
            
            val titleView = TextView(context).apply {
                text = title
                setTextColor(android.graphics.Color.WHITE)
                textSize = 16f
                setTypeface(null, android.graphics.Typeface.BOLD)
            }
            
            val contentView = TextView(context).apply {
                text = content
                setTextColor(android.graphics.Color.WHITE)
                textSize = 14f
                setPadding(0, 16, 0, 0)
            }
            
            val closeButton = android.widget.Button(context).apply {
                text = "Close"
                setTextColor(android.graphics.Color.WHITE)
                setBackgroundColor(android.graphics.Color.DKGRAY)
                setOnClickListener { hideNativeOverlay() }
            }
            
            addView(titleView)
            addView(contentView)
            addView(closeButton)
        }
        
        overlayView = view
        
        val layoutParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.CENTER_HORIZONTAL
            y = 100
        }
        
        try {
            windowManager?.addView(overlayView, layoutParams)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun hideNativeOverlay() {
        try {
            if (overlayView != null) {
                windowManager?.removeView(overlayView)
                overlayView = null
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        channel.setMethodCallHandler(null)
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
