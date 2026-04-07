package com.growtogether.services

import android.content.Context
import androidx.datastore.core.DataStore
import androidx.datastore.preferences.core.Preferences
import androidx.datastore.preferences.core.edit
import androidx.datastore.preferences.core.stringPreferencesKey
import androidx.datastore.preferences.preferencesDataStore
import com.growtogether.models.ChildProfile
import com.growtogether.models.ViewingSession
import kotlinx.coroutines.flow.firstOrNull
import kotlinx.serialization.encodeToString
import kotlinx.serialization.json.Json

private val Context.dataStore: DataStore<Preferences> by preferencesDataStore(name = "growtogether_prefs")

/**
 * Local data persistence using Jetpack DataStore (Preferences).
 * Mirrors AppPersistence.swift which uses UserDefaults + JSON encoding.
 *
 * Storage keys mirror the Swift constants:
 *   "growtogether.profile.v1"
 *   "growtogether.sessions.v1"
 */
class AppPersistence(private val context: Context) {

    private val json = Json { ignoreUnknownKeys = true }

    private val profileKey = stringPreferencesKey("growtogether.profile.v1")
    private val sessionsKey = stringPreferencesKey("growtogether.sessions.v1")

    // -----------------------------------------------------------------------
    // Profile
    // -----------------------------------------------------------------------

    suspend fun loadProfile(): ChildProfile? {
        val prefs = context.dataStore.data.firstOrNull() ?: return null
        val raw = prefs[profileKey] ?: return null
        return runCatching { json.decodeFromString<ChildProfile>(raw) }.getOrNull()
    }

    suspend fun saveProfile(profile: ChildProfile) {
        context.dataStore.edit { prefs ->
            prefs[profileKey] = json.encodeToString(profile)
        }
    }

    // -----------------------------------------------------------------------
    // Sessions
    // -----------------------------------------------------------------------

    suspend fun loadSessions(): List<ViewingSession> {
        val prefs = context.dataStore.data.firstOrNull() ?: return emptyList()
        val raw = prefs[sessionsKey] ?: return emptyList()
        return runCatching { json.decodeFromString<List<ViewingSession>>(raw) }.getOrElse { emptyList() }
    }

    suspend fun saveSessions(sessions: List<ViewingSession>) {
        context.dataStore.edit { prefs ->
            prefs[sessionsKey] = json.encodeToString(sessions)
        }
    }

    // -----------------------------------------------------------------------
    // Reset
    // -----------------------------------------------------------------------

    suspend fun clearAll() {
        context.dataStore.edit { it.clear() }
    }
}
