package dev.basharat.flutter_native_overlay

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import io.flutter.plugin.common.EventChannel

class NativeOverlayManager(private val context: Context) {
    private var windowManager: WindowManager? = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager?
    private var overlayView: View? = null
    
    // Sink to send events back to Flutter
    var eventSink: EventChannel.EventSink? = null

    fun showOverlay(
        title: String, content: String, buttonText: String, 
        backgroundColor: Int, titleColor: Int, textColor: Int, 
        buttonBgColor: Int, buttonTextColor: Int, borderRadius: Float,
        position: String, xOffset: Int, yOffset: Int
    ) {
        hideOverlay()
        
        val density = context.resources.displayMetrics.density
        
        val view = android.widget.LinearLayout(context).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            
            // Apply Rounded Corners and Background Color
            background = android.graphics.drawable.GradientDrawable().apply {
                shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                cornerRadius = borderRadius * density
                setColor(backgroundColor)
                // Add a subtle border
                setStroke((1f * density).toInt(), android.graphics.Color.parseColor("#33FFFFFF"))
            }
            
            val padding = (16 * density).toInt()
            setPadding(padding, padding, padding, padding)
            
            val titleView = TextView(context).apply {
                text = title
                setTextColor(titleColor)
                textSize = 18f
                setTypeface(null, android.graphics.Typeface.BOLD)
                setPadding(0, 0, 0, (8 * density).toInt())
            }
            
            val contentView = TextView(context).apply {
                text = content
                setTextColor(textColor)
                textSize = 14f
                setPadding(0, 0, 0, (16 * density).toInt())
            }
            
            val closeButton = android.widget.Button(context).apply {
                text = buttonText
                setTextColor(buttonTextColor)
                isAllCaps = false
                
                // Style the button
                background = android.graphics.drawable.GradientDrawable().apply {
                    shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                    cornerRadius = (borderRadius / 2) * density
                    setColor(buttonBgColor)
                }
                
                setOnClickListener { 
                    eventSink?.success(mapOf("event" to "button_clicked"))
                    hideOverlay() 
                }
            }
            
            addView(titleView)
            addView(contentView)
            addView(closeButton)
            
            setOnClickListener {
                eventSink?.success(mapOf("event" to "overlay_clicked"))
            }
        }
        
        overlayView = view
        
        val layoutParams = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = when (position) {
                "center" -> Gravity.CENTER
                "bottom" -> Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
                "topLeft" -> Gravity.TOP or Gravity.START
                "topRight" -> Gravity.TOP or Gravity.END
                "bottomLeft" -> Gravity.BOTTOM or Gravity.START
                "bottomRight" -> Gravity.BOTTOM or Gravity.END
                "top" -> Gravity.TOP or Gravity.CENTER_HORIZONTAL
                else -> Gravity.TOP or Gravity.CENTER_HORIZONTAL
            }
            x = (xOffset * density).toInt()
            y = (yOffset * density).toInt()
        }
        
        try {
            windowManager?.addView(overlayView, layoutParams)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    fun hideOverlay() {
        try {
            if (overlayView != null) {
                windowManager?.removeView(overlayView)
                overlayView = null
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
}
