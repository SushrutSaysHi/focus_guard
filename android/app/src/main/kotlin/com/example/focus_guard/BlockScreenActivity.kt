package com.example.focus_guard

import android.app.Activity
import android.os.Bundle
import android.graphics.Color
import android.widget.TextView

class BlockScreenActivity : Activity() {

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        val text = TextView(this)

        text.text =
            "🚫 This App Blocked\n\nComplete your focus session first or wait till the time limit is reset!"

        text.textSize = 24f
        text.setTextColor(Color.WHITE)
        text.setBackgroundColor(Color.BLACK)

        text.gravity = 17

        setContentView(text)
    }
}