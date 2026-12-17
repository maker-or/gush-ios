package dev.pipper.gush.explore.coin

import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp

/** The app's screens: the tick flow and a lab for each of its two animations. */
enum class Screen(val title: String) { Flow("Flow"), Seal("Seal lab"), Coin("Coin lab") }

/**
 * The way between screens, on every one of them: a pill naming the screen you're on; tap it for
 * the others.
 */
@Composable
fun ScreenMenu(current: Screen, go: (Screen) -> Unit, modifier: Modifier = Modifier) {
    var open by remember { mutableStateOf(false) }
    val ink = Color(0xFF1F1A17)
    Box(modifier) {
        Text(
            "${current.title}  ▾",
            color = ink, fontSize = 14.sp, fontWeight = FontWeight.SemiBold,
            modifier = Modifier
                .background(Color.White.copy(alpha = 0.92f), CircleShape)
                .border(1.2.dp, ink, CircleShape)
                .clickable { open = true }
                .padding(horizontal = 14.dp, vertical = 8.dp),
        )
        DropdownMenu(expanded = open, onDismissRequest = { open = false }) {
            for (s in Screen.entries) DropdownMenuItem(
                text = { Text(if (s == current) "✓  ${s.title}" else "    ${s.title}", fontSize = 16.sp) },
                onClick = { open = false; if (s != current) go(s) },
            )
        }
    }
}
