package com.growtogether.ui.navigation

import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import com.growtogether.models.AppTab
import com.growtogether.ui.screens.*
import com.growtogether.ui.theme.GrowColors
import com.growtogether.viewmodel.AppViewModel

/**
 * Top-level navigation host.
 * Mirrors ContentView + AppShellView in iOS:
 *  - If no profile → OnboardingScreen
 *  - Otherwise → AppShell with BottomNavigationBar (5 tabs)
 */
@Composable
fun AppNavHost(viewModel: AppViewModel) {
    val profile by viewModel.profile.collectAsState()

    if (profile == null) {
        OnboardingScreen(onComplete = { viewModel.completeOnboarding(it) })
    } else {
        AppShell(viewModel = viewModel)
    }
}

// ---------------------------------------------------------------------------
// App shell with bottom navigation
// ---------------------------------------------------------------------------

private data class TabItem(
    val tab: AppTab,
    val label: String,
    val icon: ImageVector
)

private val tabs = listOf(
    TabItem(AppTab.HOME, "Home", Icons.Default.Home),
    TabItem(AppTab.LIBRARY, "Library", Icons.Default.LibraryBooks),
    TabItem(AppTab.SESSION, "Session", Icons.Default.PlayCircle),
    TabItem(AppTab.INSIGHTS, "Insights", Icons.Default.BarChart),
    TabItem(AppTab.SETTINGS, "Settings", Icons.Default.Settings)
)

@Composable
private fun AppShell(viewModel: AppViewModel) {
    val activeTab by viewModel.activeTab.collectAsState()

    Scaffold(
        containerColor = GrowColors.Paper,
        bottomBar = {
            NavigationBar(containerColor = GrowColors.Card) {
                tabs.forEach { item ->
                    NavigationBarItem(
                        selected = activeTab == item.tab,
                        onClick = { viewModel.setActiveTab(item.tab) },
                        icon = { Icon(item.icon, contentDescription = item.label) },
                        label = { Text(item.label) },
                        colors = NavigationBarItemDefaults.colors(
                            selectedIconColor = GrowColors.Primary,
                            selectedTextColor = GrowColors.Primary,
                            indicatorColor = GrowColors.PrimarySoft
                        )
                    )
                }
            }
        }
    ) { innerPadding ->
        when (activeTab) {
            AppTab.HOME -> HomeScreen(viewModel)
            AppTab.LIBRARY -> LibraryScreen(viewModel)
            AppTab.SESSION -> SessionScreen(viewModel)
            AppTab.INSIGHTS -> InsightsScreen(viewModel)
            AppTab.SETTINGS -> SettingsScreen(viewModel)
        }
    }
}
