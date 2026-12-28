package com.seyit.launcher

import android.app.Activity
import android.content.Intent
import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.Gravity
import android.widget.LinearLayout
import android.widget.TextView

class MainActivity : Activity() {

    private val apps = listOf(
        "com.google.android.youtube",
        "com.android.settings",
        "com.android.camera2",
        "com.android.chrome",
        "com.google.android.apps.maps"
    )

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val layout = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            gravity = Gravity.CENTER
            setPadding(60, 0, 60, 0)
        }

        val title = TextView(this).apply {
            text = "😈"
            textSize = 60f
            gravity = Gravity.CENTER
        }

        val sub = TextView(this).apply {
            text = "şaka"
            textSize = 14f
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
        for (pkg in selected) {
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
