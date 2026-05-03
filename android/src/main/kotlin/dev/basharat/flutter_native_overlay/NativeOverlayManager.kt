package dev.basharat.flutter_native_overlay

import android.content.Context
import android.graphics.PixelFormat
import android.os.Build
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.WindowManager
import android.widget.TextView
import io.flutter.plugin.common.EventChannel

class NativeOverlayManager(private val context: Context) {
    private var windowManager: WindowManager? = context.getSystemService(Context.WINDOW_SERVICE) as WindowManager?
    private var overlayView: View? = null
    private var dismissView: View? = null
    
    // Sink to send events back to Flutter
    var eventSink: EventChannel.EventSink? = null

    fun showOverlay(
        title: String?,
        content: String?,
        buttonText: String?,
        customImageBytes: ByteArray?,
        backgroundColor: Int,
        titleColor: Int,
        textColor: Int,
        buttonBgColor: Int,
        buttonTextColor: Int,
        borderRadius: Float,
        position: String,
        xOffset: Int,
        yOffset: Int,
        showButton: Boolean = false,
        shape: String = "rounded",
        width: Float? = null,
        height: Float? = null,
        isDraggable: Boolean = true
    ) {
        hideOverlay()
        
        val density = context.resources.displayMetrics.density
        
        val view = if (customImageBytes != null) {
            val bitmap = android.graphics.BitmapFactory.decodeByteArray(customImageBytes, 0, customImageBytes.size)
            android.widget.ImageView(context).apply {
                setImageBitmap(bitmap)
                adjustViewBounds = true
                scaleType = android.widget.ImageView.ScaleType.CENTER_CROP
                if (shape == "circle" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    outlineProvider = android.view.ViewOutlineProvider.BACKGROUND
                    clipToOutline = true
                    background = android.graphics.drawable.GradientDrawable().apply {
                        this.shape = android.graphics.drawable.GradientDrawable.OVAL
                        setColor(android.graphics.Color.TRANSPARENT)
                    }
                }
                setOnClickListener {
                    eventSink?.success(mapOf("event" to "overlay_clicked"))
                }
            }
        } else {
            android.widget.LinearLayout(context).apply {
                orientation = android.widget.LinearLayout.VERTICAL
                
                // Determine the effective corner radius based on shape
                val effectiveRadius = when (shape) {
                    "circle" -> 9999f * density  // large enough to always be circular
                    "square" -> 0f
                    else -> borderRadius * density  // "rounded"
                }
                
                background = android.graphics.drawable.GradientDrawable().apply {
                    this.shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                    cornerRadius = effectiveRadius
                    setColor(backgroundColor)
                    setStroke((1f * density).toInt(), android.graphics.Color.parseColor("#33FFFFFF"))
                }
                
                // Clip to shape for hardware-accelerated circle rendering
                if (shape == "circle" && Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    outlineProvider = android.view.ViewOutlineProvider.BACKGROUND
                    clipToOutline = true
                }
                
                val padding = (16 * density).toInt()
                setPadding(padding, padding, padding, padding)
                
                val titleView = TextView(context).apply {
                    text = title ?: ""
                    setTextColor(titleColor)
                    textSize = 18f
                    setTypeface(null, android.graphics.Typeface.BOLD)
                    setPadding(0, 0, 0, (8 * density).toInt())
                }
                
                val contentView = TextView(context).apply {
                    text = content ?: ""
                    setTextColor(textColor)
                    textSize = 14f
                    setPadding(0, 0, 0, (16 * density).toInt())
                }

                addView(titleView)
                addView(contentView)
                
                if (showButton) {
                    val closeButton = android.widget.Button(context).apply {
                        text = buttonText
                        setTextColor(buttonTextColor)
                        isAllCaps = false
                        
                        background = android.graphics.drawable.GradientDrawable().apply {
                            this.shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                            cornerRadius = (borderRadius / 2) * density
                            setColor(buttonBgColor)
                        }
                        
                        setOnClickListener { 
                            eventSink?.success(mapOf("event" to "button_clicked"))
                            hideOverlay() 
                        }
                    }
                    addView(closeButton)
                }
            }
        }
        
        overlayView = view
        
        val resolvedWidth = if (width != null) (width * density).toInt() else WindowManager.LayoutParams.WRAP_CONTENT
        val resolvedHeight = if (height != null) (height * density).toInt() else WindowManager.LayoutParams.WRAP_CONTENT
        
        val layoutParams = WindowManager.LayoutParams(
            resolvedWidth,
            resolvedHeight,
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
        
        if (isDraggable) {
            var initialX = 0
            var initialY = 0
            var initialTouchX = 0f
            var initialTouchY = 0f
            var isMoving = false
            
            view.setOnTouchListener { v, event ->
                when (event.action) {
                    MotionEvent.ACTION_DOWN -> {
                        initialX = layoutParams.x
                        initialY = layoutParams.y
                        initialTouchX = event.rawX
                        initialTouchY = event.rawY
                        isMoving = false
                        showDismissView()
                        true
                    }
                    MotionEvent.ACTION_MOVE -> {
                        val deltaX = event.rawX - initialTouchX
                        val deltaY = event.rawY - initialTouchY
                        
                        if (Math.abs(deltaX) > 10 || Math.abs(deltaY) > 10) {
                            isMoving = true
                        }
                        
                        layoutParams.x = initialX + deltaX.toInt()
                        layoutParams.y = initialY + deltaY.toInt()
                        
                        try {
                            windowManager?.updateViewLayout(overlayView, layoutParams)
                        } catch (e: Exception) {
                            e.printStackTrace()
                        }
                        
                        // Check if hovering over dismiss area
                        val screenHeight = context.resources.displayMetrics.heightPixels
                        val isHovering = event.rawY > screenHeight - (150 * density)
                        updateDismissView(isHovering)
                        
                        true
                    }
                    MotionEvent.ACTION_UP -> {
                        val screenHeight = context.resources.displayMetrics.heightPixels
                        val isHovering = event.rawY > screenHeight - (150 * density)
                        
                        hideDismissView()
                        
                        if (isHovering) {
                            eventSink?.success(mapOf("event" to "overlay_dismissed"))
                            hideOverlay()
                        } else if (!isMoving) {
                            v.performClick()
                            eventSink?.success(mapOf("event" to "overlay_clicked"))
                        }
                        true
                    }
                    else -> false
                }
            }
        } else {
            view.setOnClickListener {
                eventSink?.success(mapOf("event" to "overlay_clicked"))
            }
        }
        
        try {
            windowManager?.addView(overlayView, layoutParams)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    fun hideOverlay() {
        try {
            hideDismissView()
            if (overlayView != null) {
                windowManager?.removeView(overlayView)
                overlayView = null
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun showDismissView() {
        if (dismissView != null) return
        val density = context.resources.displayMetrics.density
        
        val frameLayout = android.widget.FrameLayout(context).apply {
            background = android.graphics.drawable.GradientDrawable().apply {
                shape = android.graphics.drawable.GradientDrawable.OVAL
                setColor(android.graphics.Color.parseColor("#99000000")) // Translucent dark
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                elevation = 8f * density
            }
        }
        
        val imageView = android.widget.ImageView(context).apply {
            setImageResource(android.R.drawable.ic_menu_close_clear_cancel)
            setColorFilter(android.graphics.Color.WHITE)
            layoutParams = android.widget.FrameLayout.LayoutParams(
                android.widget.FrameLayout.LayoutParams.WRAP_CONTENT,
                android.widget.FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER
            )
        }
        
        frameLayout.addView(imageView)
        
        val size = (60 * density).toInt()
        
        val layoutParams = WindowManager.LayoutParams(
            size,
            size,
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY else WindowManager.LayoutParams.TYPE_PHONE,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
            y = (48 * density).toInt() // Margin from bottom
        }
        
        dismissView = frameLayout
        try {
            windowManager?.addView(dismissView, layoutParams)
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun hideDismissView() {
        try {
            if (dismissView != null) {
                windowManager?.removeView(dismissView)
                dismissView = null
            }
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    private fun updateDismissView(isHovering: Boolean) {
        val view = dismissView ?: return
        
        if (isHovering) {
            view.background = android.graphics.drawable.GradientDrawable().apply {
                shape = android.graphics.drawable.GradientDrawable.OVAL
                setColor(android.graphics.Color.parseColor("#FF4444")) // Solid red
            }
            view.animate().scaleX(1.2f).scaleY(1.2f).setDuration(150).start()
        } else {
            view.background = android.graphics.drawable.GradientDrawable().apply {
                shape = android.graphics.drawable.GradientDrawable.OVAL
                setColor(android.graphics.Color.parseColor("#99000000")) // Translucent dark
            }
            view.animate().scaleX(1.0f).scaleY(1.0f).setDuration(150).start()
        }
    }
}
