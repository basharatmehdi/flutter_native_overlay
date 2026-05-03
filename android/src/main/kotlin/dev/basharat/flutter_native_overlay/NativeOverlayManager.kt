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
    
    var eventSink: EventChannel.EventSink? = null
    
    private var currentPosition: String = "top"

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
        titleFontSize: Float = 18f,
        contentFontSize: Float = 14f,
        buttonFontSize: Float = 14f,
        avatarBytes: ByteArray? = null,
        avatarSize: Float = 48f,
        avatarBorderRadius: Float = 24f,
        paddingLeft: Float = 16f,
        paddingTop: Float = 16f,
        paddingRight: Float = 16f,
        paddingBottom: Float = 16f,
        isDraggable: Boolean = true
    ) {
        hideOverlay()
        this.currentPosition = position
        
        val density = context.resources.displayMetrics.density
        
        val view = if (customImageBytes != null) {
            val bitmap = android.graphics.BitmapFactory.decodeByteArray(customImageBytes, 0, customImageBytes.size)
            android.widget.ImageView(context).apply {
                setImageBitmap(bitmap)
                adjustViewBounds = true
                scaleType = android.widget.ImageView.ScaleType.CENTER_CROP
                
                // Apply shape clipping for custom images
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    outlineProvider = android.view.ViewOutlineProvider.BACKGROUND
                    clipToOutline = true
                    background = android.graphics.drawable.GradientDrawable().apply {
                        when (shape) {
                            "circle" -> {
                                this.shape = android.graphics.drawable.GradientDrawable.OVAL
                            }
                            "square" -> {
                                this.shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                                cornerRadius = 0f
                            }
                            else -> { // "rounded"
                                this.shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                                cornerRadius = borderRadius * density
                            }
                        }
                        setColor(android.graphics.Color.TRANSPARENT)
                    }
                }
                
                setOnClickListener { 
                    eventSink?.success(mapOf("event" to "overlay_clicked"))
                }
            }
        } else {
            android.widget.LinearLayout(context).apply {
                orientation = android.widget.LinearLayout.HORIZONTAL
                gravity = Gravity.CENTER_VERTICAL
                
                // Determine the effective corner radius based on shape
                val effectiveRadius = when (shape) {
                    "circle" -> {
                        if (width != null && height != null) {
                            (Math.min(width, height) / 2f) * density
                        } else {
                            9999f * density
                        }
                    }
                    "square" -> 0f
                    else -> borderRadius * density  // "rounded"
                }
                
                background = android.graphics.drawable.GradientDrawable().apply {
                    this.shape = android.graphics.drawable.GradientDrawable.RECTANGLE
                    cornerRadius = effectiveRadius
                    setColor(backgroundColor)
                    setStroke((1f * density).toInt(), android.graphics.Color.parseColor("#33FFFFFF"))
                }
                
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                    outlineProvider = android.view.ViewOutlineProvider.BACKGROUND
                    clipToOutline = true
                }
                
                setPadding(
                    (paddingLeft * density).toInt(),
                    (paddingTop * density).toInt(),
                    (paddingRight * density).toInt(),
                    (paddingBottom * density).toInt()
                )

                // Add Avatar if provided
                if (avatarBytes != null) {
                    android.util.Log.d("NativeOverlay", "Avatar bytes received: ${avatarBytes.size}")
                    val bitmap = android.graphics.BitmapFactory.decodeByteArray(avatarBytes, 0, avatarBytes.size)
                    if (bitmap != null) {
                        android.util.Log.d("NativeOverlay", "Bitmap decoded successfully: ${bitmap.width}x${bitmap.height}")
                        val avatarView = android.widget.ImageView(context).apply {
                            setImageBitmap(bitmap)
                            val sizePx = (avatarSize * density).toInt()
                            layoutParams = android.widget.LinearLayout.LayoutParams(sizePx, sizePx).apply {
                                marginEnd = (12 * density).toInt()
                            }
                            scaleType = android.widget.ImageView.ScaleType.CENTER_CROP
                            
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.LOLLIPOP) {
                                outlineProvider = object : android.view.ViewOutlineProvider() {
                                    override fun getOutline(view: android.view.View, outline: android.graphics.Outline) {
                                        outline.setRoundRect(0, 0, view.width, view.height, avatarBorderRadius * density)
                                    }
                                }
                                clipToOutline = true
                            }
                        }
                        addView(avatarView)
                    } else {
                        android.util.Log.e("NativeOverlay", "Failed to decode avatar bitmap")
                    }
                } else {
                    android.util.Log.d("NativeOverlay", "No avatar bytes received")
                }

                // Vertical container for text
                val textContainer = android.widget.LinearLayout(context).apply {
                    orientation = android.widget.LinearLayout.VERTICAL
                    layoutParams = android.widget.LinearLayout.LayoutParams(0, android.view.ViewGroup.LayoutParams.WRAP_CONTENT, 1f)
                    
                    val isTitleOnly = content.isNullOrEmpty() && !showButton
                    if (isTitleOnly && avatarBytes == null) {
                        gravity = Gravity.CENTER
                    }
                    
                    val titleView = TextView(context).apply {
                        text = title ?: ""
                        setTextColor(titleColor)
                        textSize = titleFontSize
                        setTypeface(null, android.graphics.Typeface.BOLD)
                        
                        if (isTitleOnly && avatarBytes == null) {
                            gravity = Gravity.CENTER
                            setPadding(0, 0, 0, 0)
                        } else {
                            setPadding(0, 0, 0, if (content.isNullOrEmpty()) 0 else (4 * density).toInt())
                        }
                    }
                    
                    val contentView = TextView(context).apply {
                        if (!content.isNullOrEmpty()) {
                            text = content
                            setTextColor(textColor)
                            textSize = contentFontSize
                            visibility = android.view.View.VISIBLE
                        } else {
                            visibility = android.view.View.GONE
                        }
                    }

                    addView(titleView)
                    addView(contentView)
                }
                
                addView(textContainer)
                
                if (showButton) {
                    val closeButton = android.widget.Button(context).apply {
                        text = buttonText
                        setTextColor(buttonTextColor)
                        textSize = buttonFontSize
                        isAllCaps = false
                        
                        layoutParams = android.widget.LinearLayout.LayoutParams(
                            android.view.ViewGroup.LayoutParams.WRAP_CONTENT,
                            android.view.ViewGroup.LayoutParams.WRAP_CONTENT
                        ).apply {
                            marginStart = (12 * density).toInt()
                        }
                        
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
        
        view.alpha = 0f
        val animOffset = 40f * density
        view.translationY = when {
            position.contains("top") -> -animOffset
            position.contains("bottom") -> animOffset
            else -> 0f
        }
        
        try {
            windowManager?.addView(view, layoutParams)

            view.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(400)
                .setInterpolator(android.view.animation.OvershootInterpolator(1.2f))
                .start()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    fun hideOverlay() {
        val view = overlayView ?: return
        overlayView = null
        
        val density = context.resources.displayMetrics.density
        val animOffset = 40f * density
        
        val targetY = when {
            currentPosition.contains("top") -> -animOffset
            currentPosition.contains("bottom") -> animOffset
            else -> 0f
        }
        
        try {
            hideDismissView()
            
            view.animate()
                .alpha(0f)
                .translationY(targetY)
                .setDuration(300)
                .withEndAction {
                    try {
                        windowManager?.removeView(view)
                    } catch (e: Exception) {
                        // View might already be gone
                    }
                }
                .start()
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
