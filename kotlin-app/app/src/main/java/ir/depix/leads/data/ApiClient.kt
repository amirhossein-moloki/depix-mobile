package ir.depix.leads.data

import android.os.Handler
import android.os.Looper
import com.google.gson.Gson
import com.google.gson.JsonParser
import ir.depix.leads.BuildConfig
import okhttp3.HttpUrl.Companion.toHttpUrl
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import java.util.concurrent.TimeUnit

data class ApiResult<T>(
    val success: Boolean,
    val data: T? = null,
    val errorMessage: String = "",
    val sessionExpired: Boolean = false
)

object ApiClient {
    private val gson = Gson()
    private val jsonMedia = "application/json; charset=utf-8".toMediaType()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val refreshLock = Any()

    private val client = OkHttpClient.Builder()
        .connectTimeout(15, TimeUnit.SECONDS)
        .readTimeout(20, TimeUnit.SECONDS)
        .build()

    fun login(username: String, password: String, cb: (ApiResult<AuthResponse>) -> Unit) {
        runAsync(cb) {
            val res = execute("POST", "/api/v1/auth/login", mapOf("username" to username, "password" to password), requireAuth = false, allowRefresh = false)
            if (!res.success) return@runAsync ApiResult(false, errorMessage = res.errorMessage)
            val auth = gson.fromJson(res.body, AuthResponse::class.java)
            if (auth.user?.role != "admin") {
                return@runAsync ApiResult(false, errorMessage = "این اپلیکیشن فقط برای حساب‌های ادمین فعال است.")
            }
            AuthStore.saveAuth(auth)
            ApiResult(true, auth)
        }
    }

    fun registerFcmToken(token: String, cb: ((ApiResult<Unit>) -> Unit)? = null) {
        if (token.isBlank() || !AuthStore.isLoggedIn()) {
            cb?.invoke(ApiResult(false))
            return
        }
        runAsync({ cb?.invoke(it) }) {
            val res = execute("POST", "/api/v1/auth/fcm-token", mapOf("token" to token, "platform" to "android"), requireAuth = true, allowRefresh = true)
            ApiResult(res.success, Unit, res.errorMessage, res.sessionExpired)
        }
    }

    fun logout(cb: (ApiResult<Unit>) -> Unit) {
        runAsync(cb) {
            val fcm = AuthStore.getFcmToken()
            if (fcm.isNotEmpty() && AuthStore.getAccessToken().isNotEmpty()) {
                execute("DELETE", "/api/v1/auth/fcm-token", mapOf("token" to fcm), requireAuth = true, allowRefresh = false)
            }
            val rt = AuthStore.getRefreshToken()
            if (rt.isNotEmpty()) {
                execute("POST", "/api/v1/auth/logout", mapOf("refresh_token" to rt), requireAuth = false, allowRefresh = false)
            }
            AuthStore.clearSession()
            ApiResult(true, Unit)
        }
    }

    fun getSummary(cb: (ApiResult<SummaryDto>) -> Unit) {
        runAsync(cb) {
            val res = execute("GET", "/api/v1/admin/leads/summary", null, requireAuth = true, allowRefresh = true)
            if (!res.success) return@runAsync ApiResult(false, errorMessage = res.errorMessage, sessionExpired = res.sessionExpired)
            ApiResult(true, gson.fromJson(res.body, SummaryDto::class.java))
        }
    }

    fun getLeads(page: Int, perPage: Int, status: String, leadType: String, q: String, cb: (ApiResult<LeadsPageDto>) -> Unit) {
        runAsync(cb) {
            val urlBuilder = "${BuildConfig.BASE_URL}/api/v1/admin/leads".toHttpUrl().newBuilder()
                .addQueryParameter("page", page.toString())
                .addQueryParameter("per_page", perPage.toString())
            if (status.isNotEmpty()) urlBuilder.addQueryParameter("status", status)
            if (leadType.isNotEmpty()) urlBuilder.addQueryParameter("lead_type", leadType)
            if (q.isNotEmpty()) urlBuilder.addQueryParameter("q", q)

            val fullPath = urlBuilder.build().encodedPath + "?" + (urlBuilder.build().encodedQuery ?: "")
            val res = execute("GET", fullPath, null, requireAuth = true, allowRefresh = true)
            if (!res.success) return@runAsync ApiResult(false, errorMessage = res.errorMessage, sessionExpired = res.sessionExpired)
            ApiResult(true, gson.fromJson(res.body, LeadsPageDto::class.java))
        }
    }

    fun getLeadDetail(leadId: Long, cb: (ApiResult<LeadDto>) -> Unit) {
        runAsync(cb) {
            val res = execute("GET", "/api/v1/admin/leads/$leadId", null, requireAuth = true, allowRefresh = true)
            if (!res.success) return@runAsync ApiResult(false, errorMessage = res.errorMessage, sessionExpired = res.sessionExpired)
            ApiResult(true, gson.fromJson(res.body, LeadDto::class.java))
        }
    }

    fun patchLead(leadId: Long, status: String, adminNotes: String, cb: (ApiResult<LeadDto>) -> Unit) {
        runAsync(cb) {
            val body = mapOf("status" to status, "admin_notes" to adminNotes)
            val res = execute("PATCH", "/api/v1/admin/leads/$leadId", body, requireAuth = true, allowRefresh = true)
            if (!res.success) return@runAsync ApiResult(false, errorMessage = res.errorMessage, sessionExpired = res.sessionExpired)
            ApiResult(true, gson.fromJson(res.body, LeadDto::class.java))
        }
    }

    private data class RawResponse(val success: Boolean, val body: String = "", val errorMessage: String = "", val sessionExpired: Boolean = false)

    private fun execute(method: String, path: String, bodyObj: Any?, requireAuth: Boolean, allowRefresh: Boolean): RawResponse {
        return try {
            val url = "${BuildConfig.BASE_URL}$path"
            val reqBody = bodyObj?.let { gson.toJson(it).toRequestBody(jsonMedia) }
            val builder = Request.Builder().url(url)

            when (method) {
                "GET" -> builder.get()
                "POST" -> builder.post(reqBody ?: "{}".toRequestBody(jsonMedia))
                "PATCH" -> builder.patch(reqBody ?: "{}".toRequestBody(jsonMedia))
                "DELETE" -> if (reqBody != null) builder.delete(reqBody) else builder.delete()
            }

            if (requireAuth) {
                val token = AuthStore.getAccessToken()
                if (token.isNotEmpty()) builder.header("Authorization", "Bearer $token")
            }

            client.newCall(builder.build()).execute().use { resp ->
                val respBody = resp.body?.string().orEmpty()
                if (resp.isSuccessful) {
                    return RawResponse(true, respBody)
                }
                if (resp.code == 401 && requireAuth && allowRefresh) {
                    if (refreshTokenSync()) {
                        return execute(method, path, bodyObj, requireAuth = true, allowRefresh = false)
                    } else {
                        AuthStore.clearSession()
                        return RawResponse(false, errorMessage = "نشست شما منقضی شده است. لطفاً دوباره وارد شوید.", sessionExpired = true)
                    }
                }
                RawResponse(false, errorMessage = parseError(resp.code, respBody))
            }
        } catch (_: Exception) {
            RawResponse(false, errorMessage = "خطا در برقراری ارتباط با سرور. اتصال اینترنت را بررسی کنید.")
        }
    }

    private fun refreshTokenSync(): Boolean {
        val rtBefore = AuthStore.getRefreshToken()
        synchronized(refreshLock) {
            val currentRt = AuthStore.getRefreshToken()
            if (currentRt.isEmpty()) return false
            if (currentRt != rtBefore) return true

            val res = execute("POST", "/api/v1/auth/refresh", mapOf("refresh_token" to currentRt), requireAuth = false, allowRefresh = false)
            if (!res.success) return false
            val auth = gson.fromJson(res.body, AuthResponse::class.java)
            AuthStore.saveAuth(auth)
            return true
        }
    }

    private fun parseError(code: Int, body: String): String {
        try {
            if (body.trim().startsWith("{")) {
                val obj = JsonParser.parseString(body).asJsonObject
                obj.get("detail")?.asString?.takeIf { it.isNotBlank() }?.let { return it }
                obj.get("message")?.asString?.takeIf { it.isNotBlank() }?.let { return it }
            }
        } catch (_: Exception) { }

        return when (code) {
            401 -> "نام کاربری یا رمز عبور اشتباه است."
            403 -> "شما دسترسی لازم برای این عملیات را ندارید."
            404 -> "مورد درخواستی یافت نشد."
            else -> "خطای سرور (کد $code)"
        }
    }

    private fun <T> runAsync(cb: (ApiResult<T>) -> Unit, block: () -> ApiResult<T>) {
        Thread {
            val res = block()
            mainHandler.post { cb(res) }
        }.start()
    }
}
