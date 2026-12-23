package ir.depix.leads.ui

import android.content.Context
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.view.Gravity
import android.widget.Button
import android.widget.EditText
import android.widget.LinearLayout
import android.widget.TextView

object UiHelpers {
    const val BG_PRIMARY = 0xFFFFFFFF.toInt()
    const val BG_SECONDARY = 0xFFF8F8FA.toInt()
    const val BG_TERTIARY = 0xFFF1F1F4.toInt()
    const val SURFACE_INVERSE = 0xFF000000.toInt()
    const val TEXT_PRIMARY = 0xFF000000.toInt()
    const val TEXT_SECONDARY = 0xFF52525B.toInt()
    const val TEXT_MUTED = 0xFF8E8E93.toInt()
    const val TEXT_INVERSE = 0xFFFFFFFF.toInt()
    const val BRAND_600 = 0xFF991325.toInt()
    const val BORDER_SUBTLE = 0xFFE4E4E7.toInt()
    const val SUCCESS = 0xFF15803D.toInt()
    const val SUCCESS_BG = 0xFFF0FDF4.toInt()
    const val WARNING = 0xFFB45309.toInt()
    const val ERROR = 0xFFB91C1C.toInt()

    fun dp(ctx: Context, v: Int): Int = (v * ctx.resources.displayMetrics.density).toInt()

    fun roundedBg(ctx: Context, fillColor: Int, strokeColor: Int = fillColor, strokeDp: Int = 0, radiusDp: Int = 12): GradientDrawable {
        return GradientDrawable().apply {
            setColor(fillColor)
            cornerRadius = dp(ctx, radiusDp).toFloat()
            if (strokeDp > 0) setStroke(dp(ctx, strokeDp), strokeColor)
        }
    }

    fun makeCard(ctx: Context, radiusDp: Int = 22): LinearLayout {
        return LinearLayout(ctx).apply {
            orientation = LinearLayout.VERTICAL
            background = roundedBg(ctx, BG_PRIMARY, BORDER_SUBTLE, 1, radiusDp)
            val p = dp(ctx, 16)
            setPadding(p, dp(ctx, 14), p, dp(ctx, 14))
        }
    }

    fun makeLabel(ctx: Context, text: String, sp: Float, color: Int, bold: Boolean = false, center: Boolean = false): TextView {
        return TextView(ctx).apply {
            this.text = text
            textSize = sp
            setTextColor(color)
            if (bold) setTypeface(typeface, Typeface.BOLD)
            gravity = if (center) Gravity.CENTER else (Gravity.RIGHT or Gravity.CENTER_VERTICAL)
        }
    }

    fun makeButton(ctx: Context, text: String, bg: Int, textColor: Int, radiusDp: Int = 12, strokeColor: Int = bg, strokeDp: Int = 0): Button {
        return Button(ctx).apply {
            this.text = text
            textSize = 13f
            isAllCaps = false
            setTextColor(textColor)
            setTypeface(typeface, Typeface.BOLD)
            background = roundedBg(ctx, bg, strokeColor, strokeDp, radiusDp)
            setPadding(dp(ctx, 12), dp(ctx, 6), dp(ctx, 12), dp(ctx, 6))
            minHeight = 0
            minimumHeight = 0
        }
    }

    fun makeInput(ctx: Context, hint: String): EditText {
        return EditText(ctx).apply {
            this.hint = hint
            textSize = 14f
            setTextColor(TEXT_PRIMARY)
            setHintTextColor(TEXT_MUTED)
            background = roundedBg(ctx, BG_SECONDARY, BORDER_SUBTLE, 1, 12)
            gravity = Gravity.RIGHT or Gravity.CENTER_VERTICAL
            val p = dp(ctx, 12)
            setPadding(p, dp(ctx, 10), p, dp(ctx, 10))
        }
    }
}
