package com.seyit.launcher

import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.widget.TextView
import android.view.Gravity
import android.graphics.Color
import android.widget.LinearLayout
import androidx.appcompat.app.AppCompatActivity

class MainActivity : AppCompatActivity() {

    private val apps = listOf(
        "com.google.android.youtube" to "YouTube",
        "com.android.settings" to "Ayarlar",
        "com.android.camera2" to "Kamera",
        "com.android.chrome" to "Chrome",
        "com.google.android.apps.maps" to "Maps"
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(60, 0, 60, 0)
            setBackgroundColor(Color.parseColor("#0a0a0f"))
        }

        val title = TextView(this).apply {
            text = "😈"
            textSize = 60f
            gravity = Gravity.CENTER
        }

        val sub = TextView(this).apply {
            text = "şaka"
            textSize = 14f
            setTextColor(Color.parseColor("#666666"))
            gravity = Gravity.CENTER
            setPadding(0, 20, 0, 0)
        }

        layout.addView(title)
        layout.addView(sub)
        setContentView(layout)

        Handler(Looper.getMainLooper()).postDelayed({
            openApps()
        }, 1500)
    }

    private fun openApps() {
        val selected = apps.shuffled().take(3)

        var delay = 0L
        for ((pkg, _) in selected) {
            Handler(Looper.getMainLooper()).postDelayed({
                try {
                    val intent = packageManager.getLaunchIntentForPackage(pkg)
                    if (intent != null) {
                        intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        startActivity(intent)
                    }
                } catch (_: Exception) { }
            }, delay)
            delay += 800
        }

        Handler(Looper.getMainLooper()).postDelayed({
            finishAndRemoveTask()
        }, delay + 1000)
    }
}
