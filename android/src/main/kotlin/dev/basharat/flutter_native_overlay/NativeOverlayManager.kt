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
    
    // Timer management
    private val handler = android.os.Handler(android.os.Looper.getMainLooper())
    private var currentDismissRunnable: Runnable? = null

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
        isDraggable: Boolean = true,
        durationMs: Long? = null,
        showProgressBar: Boolean = true,
        progressBarColor: Int = android.graphics.Color.GREEN,
        progressBarHeight: Float = 4f
    ) {
        // Hide existing overlay instantly to avoid overlap flicker
        hideOverlay(instant = true)
        this.currentPosition = position
        
        val density = context.resources.displayMetrics.density
        
        // Create the card container (Vertical)
        val cardContainer = android.widget.LinearLayout(context).apply {
            orientation = android.widget.LinearLayout.VERTICAL
            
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
                else -> borderRadius * density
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
                elevation = 8f * density
            }
        }

        val contentLayout = if (customImageBytes != null) {
            val bitmap = android.graphics.BitmapFactory.decodeByteArray(customImageBytes, 0, customImageBytes.size)
            android.widget.ImageView(context).apply {
                setImageBitmap(bitmap)
                adjustViewBounds = true
                scaleType = android.widget.ImageView.ScaleType.CENTER_CROP
                layoutParams = android.widget.LinearLayout.LayoutParams(
                    android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                    android.view.ViewGroup.LayoutParams.WRAP_CONTENT
                )
                
                setOnClickListener { 
                    eventSink?.success(mapOf("event" to "overlay_clicked"))
                }
            }
        } else {
            android.widget.LinearLayout(context).apply {
                orientation = android.widget.LinearLayout.HORIZONTAL
                val shouldCenter = (content.isNullOrEmpty() && !showButton && avatarBytes == null) || shape == "circle"
                gravity = if (shouldCenter) Gravity.CENTER else Gravity.CENTER_VERTICAL
                layoutParams = android.widget.LinearLayout.LayoutParams(
                    android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                    if (shouldCenter) android.view.ViewGroup.LayoutParams.MATCH_PARENT
                    else android.view.ViewGroup.LayoutParams.WRAP_CONTENT
                )
                
                setPadding(
                    (paddingLeft * density).toInt(),
                    (paddingTop * density).toInt(),
                    (paddingRight * density).toInt(),
                    (paddingBottom * density).toInt()
                )

                if (avatarBytes != null) {
                    val bitmap = android.graphics.BitmapFactory.decodeByteArray(avatarBytes, 0, avatarBytes.size)
                    if (bitmap != null) {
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
                    }
                }

                val textContainer = android.widget.LinearLayout(context).apply {
                    orientation = android.widget.LinearLayout.VERTICAL
                    val shouldCenter = (content.isNullOrEmpty() && !showButton && avatarBytes == null) || shape == "circle"
                    layoutParams = android.widget.LinearLayout.LayoutParams(
                        0,
                        if (shouldCenter) android.view.ViewGroup.LayoutParams.MATCH_PARENT
                        else android.view.ViewGroup.LayoutParams.WRAP_CONTENT,
                        1f
                    )
                    if (shouldCenter) {
                        gravity = Gravity.CENTER
                    }
                    
                    val titleView = TextView(context).apply {
                        text = title ?: ""
                        setTextColor(titleColor)
                        textSize = titleFontSize
                        setTypeface(null, android.graphics.Typeface.BOLD)
                        if (shouldCenter) {
                            gravity = Gravity.CENTER
                        } else {
                            setPadding(0, 0, 0, if (content.isNullOrEmpty()) 0 else (4 * density).toInt())
                        }
                    }
                    
                    val contentView = TextView(context).apply {
                        if (!content.isNullOrEmpty()) {
                            text = content
                            setTextColor(textColor)
                            textSize = contentFontSize
                            if (shouldCenter) {
                                gravity = Gravity.CENTER
                            }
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
        
        cardContainer.addView(contentLayout)
        
        if (durationMs != null && showProgressBar) {
            if (shape == "circle") {
                val progressView = CircularProgressView(
                    context, 
                    progressBarColor, 
                    progressBarHeight * density
                ).apply {
                    layoutParams = android.widget.FrameLayout.LayoutParams(
                        android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                        android.view.ViewGroup.LayoutParams.MATCH_PARENT
                    )
                }
                
                val frameLayout = android.widget.FrameLayout(context).apply {
                    layoutParams = android.widget.LinearLayout.LayoutParams(
                        android.view.ViewGroup.LayoutParams.WRAP_CONTENT,
                        android.view.ViewGroup.LayoutParams.WRAP_CONTENT
                    )
                }
                
                cardContainer.parent?.let { (it as android.view.ViewGroup).removeView(cardContainer) }
                frameLayout.addView(cardContainer)
                frameLayout.addView(progressView)
                
                val anim = android.animation.ValueAnimator.ofFloat(1f, 0f)
                anim.duration = durationMs
                anim.interpolator = android.view.animation.LinearInterpolator()
                anim.addUpdateListener {
                    progressView.setProgress(it.animatedValue as Float)
                }
                anim.start()
                
                overlayView = frameLayout
            } else {
                // Linear Progress
                val progressBar = android.view.View(context).apply {
                    setBackgroundColor(progressBarColor)
                    layoutParams = android.widget.LinearLayout.LayoutParams(
                        android.view.ViewGroup.LayoutParams.MATCH_PARENT,
                        (progressBarHeight * density).toInt()
                    )
                    pivotX = 0f
                }
                cardContainer.addView(progressBar)
                
                val anim = android.animation.ObjectAnimator.ofFloat(progressBar, "scaleX", 1f, 0f)
                anim.duration = durationMs
                anim.interpolator = android.view.animation.LinearInterpolator()
                anim.start()
                
                overlayView = cardContainer
            }
            
            currentDismissRunnable = Runnable { hideOverlay() }
            handler.postDelayed(currentDismissRunnable!!, durationMs)
        } else if (durationMs != null) {
            currentDismissRunnable = Runnable { hideOverlay() }
            handler.postDelayed(currentDismissRunnable!!, durationMs)
            overlayView = cardContainer
        } else {
            overlayView = cardContainer
        }
        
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
        
        val viewToListen = overlayView ?: cardContainer
        
        if (isDraggable) {
            var initialX = 0
            var initialY = 0
            var initialTouchX = 0f
            var initialTouchY = 0f
            var isMoving = false
            
            viewToListen.setOnTouchListener { v, event ->
                when (event.action) {
                    android.view.MotionEvent.ACTION_DOWN -> {
                        initialX = layoutParams.x
                        initialY = layoutParams.y
                        initialTouchX = event.rawX
                        initialTouchY = event.rawY
                        isMoving = false
                        showDismissView()
                        true
                    }
                    android.view.MotionEvent.ACTION_MOVE -> {
                        val deltaX = event.rawX - initialTouchX
                        val deltaY = event.rawY - initialTouchY
                        if (Math.abs(deltaX) > 10f || Math.abs(deltaY) > 10f) {
                            isMoving = true
                        }
                        layoutParams.x = initialX + deltaX.toInt()
                        layoutParams.y = initialY + deltaY.toInt()
                        try {
                            windowManager?.updateViewLayout(viewToListen, layoutParams)
                        } catch (e: Exception) {
                            e.printStackTrace()
                        }
                        val screenHeight = context.resources.displayMetrics.heightPixels
                        val isHovering = event.rawY > screenHeight - (150 * density)
                        updateDismissView(isHovering)
                        true
                    }
                    android.view.MotionEvent.ACTION_UP -> {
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
            viewToListen.setOnClickListener {
                eventSink?.success(mapOf("event" to "overlay_clicked"))
            }
        }
        
        try {
            val viewToDisplay = overlayView ?: cardContainer
            windowManager?.addView(viewToDisplay, layoutParams)
            viewToDisplay.alpha = 0f
            val animOffset = 40f * density
            viewToDisplay.translationY = when {
                position.contains("top") -> -animOffset
                position.contains("bottom") -> animOffset
                else -> 0f
            }
            
            viewToDisplay.animate()
                .alpha(1f)
                .translationY(0f)
                .setDuration(400)
                .setInterpolator(android.view.animation.OvershootInterpolator(1.2f))
                .start()
        } catch (e: Exception) {
            e.printStackTrace()
        }
    }
    
    fun hideOverlay(instant: Boolean = false) {
        currentDismissRunnable?.let { handler.removeCallbacks(it) }
        currentDismissRunnable = null
        
        val view = overlayView ?: return
        overlayView = null
        
        if (instant) {
            try {
                windowManager?.removeView(view)
            } catch (e: Exception) {
                e.printStackTrace()
            }
            return
        }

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
                .setDuration(250)
                .setInterpolator(android.view.animation.AccelerateInterpolator())
                .setListener(object : android.animation.AnimatorListenerAdapter() {
                    override fun onAnimationEnd(animation: android.animation.Animator) {
                        try {
                            view.visibility = android.view.View.GONE
                            windowManager?.removeView(view)
                        } catch (e: Exception) {
                            // View might already be gone
                        }
                    }
                })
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
    
    private inner class CircularProgressView(
        context: Context,
        private val color: Int,
        private val strokeWidth: Float
    ) : android.view.View(context) {
        private val paint = android.graphics.Paint().apply {
            this.color = this@CircularProgressView.color
            this.strokeWidth = this@CircularProgressView.strokeWidth
            this.style = android.graphics.Paint.Style.STROKE
            this.isAntiAlias = true
            this.strokeCap = android.graphics.Paint.Cap.ROUND
        }
        
        private val rectF = android.graphics.RectF()
        private var progress = 1f

        fun setProgress(value: Float) {
            progress = value
            invalidate()
        }

        override fun onDraw(canvas: android.graphics.Canvas) {
            super.onDraw(canvas)
            val padding = strokeWidth / 2f
            rectF.set(padding, padding, this.width.toFloat() - padding, this.height.toFloat() - padding)
            // Start from top (-90 degrees)
            canvas.drawArc(rectF, -90f, 360f * progress, false, paint)
        }
    }
}
