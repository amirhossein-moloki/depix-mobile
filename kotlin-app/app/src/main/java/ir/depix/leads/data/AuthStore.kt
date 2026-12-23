package ir.depix.leads.data

import android.content.Context
import android.content.SharedPreferences

object AuthStore {
    private const val PREFS = "depix_auth_store"
    private const val KEY_ACCESS = "access_token"
    private const val KEY_REFRESH = "refresh_token"
    private const val KEY_FCM = "fcm_token"
    private const val KEY_USERNAME = "username"
    private const val KEY_ROLE = "role"

    private lateinit var prefs: SharedPreferences

    fun init(context: Context) {
        if (!::prefs.isInitialized) {
            prefs = context.applicationContext.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        }
    }

    fun isLoggedIn(): Boolean = getAccessToken().isNotEmpty() && getRefreshToken().isNotEmpty()

    fun saveAuth(res: AuthResponse) {
        prefs.edit()
            .putString(KEY_ACCESS, res.accessToken)
            .putString(KEY_REFRESH, res.refreshToken)
            .putString(KEY_USERNAME, res.user?.username ?: "")
            .putString(KEY_ROLE, res.user?.role ?: "")
            .apply()
    }

    fun saveFcmToken(token: String) {
        prefs.edit().putString(KEY_FCM, token).apply()
    }

    fun getAccessToken(): String = prefs.getString(KEY_ACCESS, "") ?: ""
    fun getRefreshToken(): String = prefs.getString(KEY_REFRESH, "") ?: ""
    fun getFcmToken(): String = prefs.getString(KEY_FCM, "") ?: ""

    fun clearSession() {
        val fcm = getFcmToken()
        prefs.edit().clear().putString(KEY_FCM, fcm).apply()
    }
}
