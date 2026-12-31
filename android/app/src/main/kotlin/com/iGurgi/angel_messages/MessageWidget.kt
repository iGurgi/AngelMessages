package com.iGurgi.angel_messages

import android.content.Context
import android.graphics.Typeface
import android.net.Uri
import android.text.Layout
import android.text.StaticLayout
import android.text.TextPaint
import android.util.TypedValue
import androidx.compose.runtime.Composable
import androidx.compose.ui.unit.DpSize
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import androidx.glance.ColorFilter
import androidx.glance.GlanceId
import androidx.glance.GlanceModifier
import androidx.glance.ImageProvider
import androidx.glance.LocalContext
import androidx.glance.LocalSize
import androidx.glance.action.clickable
import androidx.glance.appwidget.GlanceAppWidget
import androidx.glance.appwidget.SizeMode
import androidx.glance.appwidget.appWidgetBackground
import androidx.glance.appwidget.provideContent
import androidx.glance.background
import androidx.glance.currentState
import androidx.glance.layout.Alignment
import androidx.glance.layout.Column
import androidx.glance.layout.Spacer
import androidx.glance.layout.fillMaxSize
import androidx.glance.layout.height
import androidx.glance.layout.padding
import androidx.glance.text.FontFamily
import androidx.glance.text.FontWeight
import androidx.glance.text.Text
import androidx.glance.text.TextStyle
import androidx.glance.unit.ColorProvider
import es.antonborri.home_widget.HomeWidgetGlanceState
import es.antonborri.home_widget.HomeWidgetGlanceStateDefinition
import es.antonborri.home_widget.HomeWidgetGlanceWidgetReceiver
import es.antonborri.home_widget.actionStartActivity
import org.json.JSONArray

/** Its name is also in `widget_gateway.dart`. */
class MessageWidgetReceiver : HomeWidgetGlanceWidgetReceiver<MessageWidget>() {
    override val glanceAppWidget = MessageWidget()
}

/** Shows the message whose time has come from those `widget_gateway.dart` saved. */
class MessageWidget : GlanceAppWidget() {
    override val stateDefinition = HomeWidgetGlanceStateDefinition()

    override val sizeMode = SizeMode.Exact

    override suspend fun provideGlance(context: Context, id: GlanceId) = provideContent {
        val saved = currentState<HomeWidgetGlanceState>().preferences.getString("messages", null)
        val message = currentMessage(saved) ?: WidgetMessage(
            title = context.getString(R.string.app_name),
            body = context.getString(R.string.widget_empty),
            link = "angelmessages://open",
        )
        MessageContent(message)
    }
}

private class WidgetMessage(val title: String, val body: String, val link: String)

/** The last message that has started. If the clock was set back, that is the first one. */
private fun currentMessage(saved: String?): WidgetMessage? {
    val messages = JSONArray(saved ?: return null)
    if (messages.length() == 0) return null
    val now = System.currentTimeMillis()
    val index = (0 until messages.length())
        .lastOrNull { messages.getJSONObject(it).getLong("from") <= now } ?: 0
    val message = messages.getJSONObject(index)
    return WidgetMessage(
        title = message.getString("title"),
        body = message.getString("body"),
        link = message.getString("link"),
    )
}

private val padding = 16.dp
private val gap = 4.dp
private const val TITLE_SIZE = 18
private const val BODY_SIZE = 14

@Composable
private fun MessageContent(message: WidgetMessage) {
    val context = LocalContext.current
    val lines = linesThatFit(context, message.title, LocalSize.current)
    Column(
        modifier = GlanceModifier
            .fillMaxSize()
            .appWidgetBackground()
            // Tinted, so that the background and text always change to dark mode together.
            .background(
                ImageProvider(R.drawable.widget_background),
                colorFilter = ColorFilter.tint(ColorProvider(R.color.widget_background)),
            )
            .padding(padding)
            .clickable(actionStartActivity<MainActivity>(context, Uri.parse(message.link))),
        verticalAlignment = Alignment.CenterVertically,
    ) {
        Text(
            text = message.title,
            style = TextStyle(
                color = ColorProvider(R.color.widget_title),
                fontSize = TITLE_SIZE.sp,
                fontWeight = FontWeight.Bold,
                fontFamily = FontFamily.Serif,
            ),
            maxLines = lines.title,
        )
        if (lines.body > 0) {
            Spacer(GlanceModifier.height(gap))
            Text(
                text = message.body,
                style = TextStyle(
                    color = ColorProvider(R.color.widget_body),
                    fontSize = BODY_SIZE.sp,
                ),
                maxLines = lines.body,
            )
        }
    }
}

private class Lines(val title: Int, val body: Int)

/**
 * Android cuts text off in the middle of a line unless it knows how many lines fit. The title comes
 * first, and the body gets the lines that are left.
 */
private fun linesThatFit(context: Context, title: String, size: DpSize): Lines {
    val metrics = context.resources.displayMetrics
    fun paint(sp: Int, typeface: Typeface) = TextPaint().apply {
        textSize = TypedValue.applyDimension(TypedValue.COMPLEX_UNIT_SP, sp.toFloat(), metrics)
        this.typeface = typeface
    }
    fun lineHeight(paint: TextPaint) = paint.fontMetrics.run { bottom - top }

    val width = ((size.width - padding * 2).value * metrics.density).toInt().coerceAtLeast(1)
    val height = (size.height - padding * 2).value * metrics.density
    val titlePaint = paint(TITLE_SIZE, Typeface.create(Typeface.SERIF, Typeface.BOLD))
    val titleLines = StaticLayout.Builder
        .obtain(title, 0, title.length, titlePaint, width)
        .setBreakStrategy(Layout.BREAK_STRATEGY_HIGH_QUALITY)
        .build()
        .lineCount
        .coerceAtMost((height / lineHeight(titlePaint)).toInt())
        .coerceAtLeast(1)
    val left = height - titleLines * lineHeight(titlePaint) - gap.value * metrics.density
    val bodyLines = left / lineHeight(paint(BODY_SIZE, Typeface.DEFAULT))
    return Lines(title = titleLines, body = bodyLines.toInt().coerceAtLeast(0))
}
