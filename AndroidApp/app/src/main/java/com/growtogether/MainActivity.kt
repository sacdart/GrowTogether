package com.growtogether

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.viewModels
import com.growtogether.ui.navigation.AppNavHost
import com.growtogether.ui.theme.GrowTheme
import com.growtogether.viewmodel.AppViewModel

/**
 * Single-activity host.  Mirrors ContentView + AppShellView entry point in iOS.
 */
class MainActivity : ComponentActivity() {

    private val viewModel: AppViewModel by viewModels {
        AppViewModel.Factory(applicationContext)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            GrowTheme {
                AppNavHost(viewModel = viewModel)
            }
        }
    }
}
