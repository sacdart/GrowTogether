package com.growtogether.viewmodel

import android.content.Context
import androidx.lifecycle.ViewModel
import androidx.lifecycle.ViewModelProvider
import androidx.lifecycle.viewModelScope
import com.growtogether.models.*
import com.growtogether.services.AppPersistence
import com.growtogether.services.RecommendationEngine
import kotlinx.coroutines.Job
import kotlinx.coroutines.delay
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update
import kotlinx.coroutines.launch

/**
 * Central state container – mirrors AppStore.swift (@Observable class).
 *
 * Uses Kotlin StateFlow so Compose screens observe changes reactively.
 */
class AppViewModel(
    private val persistence: AppPersistence,
    private val engine: RecommendationEngine = RecommendationEngine()
) : ViewModel() {

    // -----------------------------------------------------------------------
    // State
    // -----------------------------------------------------------------------

    private val _profile = MutableStateFlow<ChildProfile?>(null)
    val profile: StateFlow<ChildProfile?> = _profile.asStateFlow()

    private val _activeTab = MutableStateFlow(AppTab.HOME)
    val activeTab: StateFlow<AppTab> = _activeTab.asStateFlow()

    private val _selectedMoment = MutableStateFlow(RoutineMoment.BUSY_HOME)
    val selectedMoment: StateFlow<RoutineMoment> = _selectedMoment.asStateFlow()

    private val _selectedAreaFilter = MutableStateFlow<DevelopmentalArea?>(null)
    val selectedAreaFilter: StateFlow<DevelopmentalArea?> = _selectedAreaFilter.asStateFlow()

    private val _recommendations = MutableStateFlow<List<VideoRecommendationCard>>(emptyList())
    val recommendations: StateFlow<List<VideoRecommendationCard>> = _recommendations.asStateFlow()

    private val _sessions = MutableStateFlow<List<ViewingSession>>(emptyList())
    val sessions: StateFlow<List<ViewingSession>> = _sessions.asStateFlow()

    private val _currentSession = MutableStateFlow<ActiveSession?>(null)
    val currentSession: StateFlow<ActiveSession?> = _currentSession.asStateFlow()

    private val _completionSummary = MutableStateFlow<CompletedSessionSummary?>(null)
    val completionSummary: StateFlow<CompletedSessionSummary?> = _completionSummary.asStateFlow()

    private val _coachTip = MutableStateFlow("")
    val coachTip: StateFlow<String> = _coachTip.asStateFlow()

    private val _homeHeadline = MutableStateFlow("")
    val homeHeadline: StateFlow<String> = _homeHeadline.asStateFlow()

    private val _isRefreshing = MutableStateFlow(false)
    val isRefreshing: StateFlow<Boolean> = _isRefreshing.asStateFlow()

    private var countdownJob: Job? = null

    // -----------------------------------------------------------------------
    // Initialization – mirrors bootstrap() in Swift
    // -----------------------------------------------------------------------

    init {
        viewModelScope.launch {
            val savedProfile = persistence.loadProfile()
            val savedSessions = persistence.loadSessions()
            _sessions.value = savedSessions
            if (savedProfile != null) {
                _profile.value = savedProfile
                refreshRecommendations()
            }
        }
    }

    // -----------------------------------------------------------------------
    // Onboarding
    // -----------------------------------------------------------------------

    /** Called after the user fills out the onboarding form. */
    fun completeOnboarding(profile: ChildProfile) {
        viewModelScope.launch {
            persistence.saveProfile(profile)
            _profile.value = profile
            refreshRecommendations()
        }
    }

    // -----------------------------------------------------------------------
    // Recommendations
    // -----------------------------------------------------------------------

    fun refreshRecommendations() {
        val p = _profile.value ?: return
        viewModelScope.launch {
            _isRefreshing.value = true
            val recs = engine.makeRecommendations(p, _selectedMoment.value, _sessions.value)
            _recommendations.value = recs
            _coachTip.value = engine.coachTip(p, _selectedMoment.value)
            _homeHeadline.value = engine.homeHeadline(p, _selectedMoment.value)
            _isRefreshing.value = false
        }
    }

    fun selectMoment(moment: RoutineMoment) {
        _selectedMoment.value = moment
        refreshRecommendations()
    }

    fun selectAreaFilter(area: DevelopmentalArea?) {
        _selectedAreaFilter.value = area
    }

    // -----------------------------------------------------------------------
    // Session management
    // -----------------------------------------------------------------------

    /** Begin a new viewing session. */
    fun startSession(mode: ParentSupportMode) {
        val moment = _selectedMoment.value
        val choices = _recommendations.value.take(3)
        _completionSummary.value = null
        _currentSession.value = ActiveSession(
            mode = mode,
            moment = moment,
            availableChoices = choices
        )
    }

    /** User picks a video from the 3 choices. */
    fun pickRecommendation(card: VideoRecommendationCard) {
        _currentSession.update { it?.copy(selectedRecommendation = card) }
    }

    /** "End after this video" – starts the 8-second countdown. */
    fun beginEndingFlow() {
        val profile = _profile.value ?: return
        val moment = _selectedMoment.value
        val cue = engine.transitionCue(profile.age, moment)

        _currentSession.update { it?.copy(countdownSeconds = 8, transitionMessage = cue) }

        countdownJob?.cancel()
        countdownJob = viewModelScope.launch {
            for (remaining in 7 downTo 0) {
                delay(1_000)
                _currentSession.update { it?.copy(countdownSeconds = remaining) }
            }
            // Auto-finish when countdown hits 0
            finishSession(endedSmoothly = true)
        }
    }

    /** End session with an explicit smooth/quick indicator. */
    fun finishSession(endedSmoothly: Boolean) {
        countdownJob?.cancel()
        val session = _currentSession.value ?: return
        val profile = _profile.value ?: return
        val rec = session.selectedRecommendation ?: return

        val record = ViewingSession(
            childName = profile.name,
            videoTitle = rec.video.title,
            developmentalArea = rec.video.developmentalArea,
            durationMinutes = rec.video.durationMinutes,
            mode = session.mode,
            moment = session.moment,
            endedSmoothly = endedSmoothly,
            followUpActivity = rec.support.followUpActivity,
            usedAIGuidance = rec.isAIGenerated
        )

        val updated = _sessions.value + record

        viewModelScope.launch {
            persistence.saveSessions(updated)
        }

        _sessions.value = updated
        _completionSummary.value = CompletedSessionSummary(
            title = rec.video.title,
            followUpActivity = rec.support.followUpActivity,
            coViewPrompt = rec.support.coViewPrompt,
            endedSmoothly = endedSmoothly,
            usedAIGuidance = rec.isAIGenerated
        )
        _currentSession.value = null
        refreshRecommendations()
    }

    /** Cancel without saving. */
    fun cancelSession() {
        countdownJob?.cancel()
        _currentSession.value = null
    }

    /** Go back to the 3-choice screen from the player. */
    fun reopenChoices() {
        countdownJob?.cancel()
        _currentSession.update { it?.copy(selectedRecommendation = null, countdownSeconds = null) }
    }

    fun dismissCompletionSummary() {
        _completionSummary.value = null
    }

    // -----------------------------------------------------------------------
    // Settings
    // -----------------------------------------------------------------------

    fun resetAllData() {
        viewModelScope.launch {
            persistence.clearAll()
            countdownJob?.cancel()
            _profile.value = null
            _sessions.value = emptyList()
            _recommendations.value = emptyList()
            _currentSession.value = null
            _completionSummary.value = null
        }
    }

    fun setActiveTab(tab: AppTab) {
        _activeTab.value = tab
    }

    // -----------------------------------------------------------------------
    // Analytics helper
    // -----------------------------------------------------------------------

    fun weeklyDigest() = engine.weeklyDigest(_sessions.value)

    // -----------------------------------------------------------------------
    // Factory
    // -----------------------------------------------------------------------

    class Factory(private val context: Context) : ViewModelProvider.Factory {
        @Suppress("UNCHECKED_CAST")
        override fun <T : ViewModel> create(modelClass: Class<T>): T =
            AppViewModel(AppPersistence(context)) as T
    }
}
