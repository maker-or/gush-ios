package dev.pipper.gush.explore

import android.os.Bundle
import android.view.WindowManager
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.core.view.WindowCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import dev.pipper.gush.explore.coin.CoinMomentScreen
import dev.pipper.gush.explore.coin.Screen
import dev.pipper.gush.explore.coin.SealLabScreen
import dev.pipper.gush.explore.coin.TickFlowScreen

/** Explorations for Gush, to try on an Android phone: the tick flow, and the coin moment's lab. */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        // full screen, like the iOS screen (status bar hidden), and the phone stays awake while you watch
        WindowCompat.getInsetsController(window, window.decorView).apply {
            hide(WindowInsetsCompat.Type.statusBars())
            systemBarsBehavior = WindowInsetsControllerCompat.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
        setContent {
            // the tick flow, and a lab for each of its two animations
            var screen by remember { mutableStateOf(Screen.Flow) }
            val go = { s: Screen -> screen = s }
            when (screen) {
                Screen.Coin -> CoinMomentScreen(go)
                Screen.Seal -> SealLabScreen(go)
                Screen.Flow -> TickFlowScreen(go)
            }
        }
    }
}
