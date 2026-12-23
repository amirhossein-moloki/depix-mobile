package ir.depix.leads.data

import android.graphics.Color
import com.google.gson.annotations.SerializedName

data class UserDto(
    val id: Long = 0,
    val username: String = "",
    val role: String = "",
    @SerializedName("is_active") val isActive: Boolean = true
)

data class AuthResponse(
    @SerializedName("access_token") val accessToken: String = "",
    @SerializedName("refresh_token") val refreshToken: String = "",
    val user: UserDto? = null
)

data class SourceServiceDto(
    val id: Long = 0,
    val slug: String? = null,
    val name: String? = null
)

data class LeadDto(
    val id: Long = 0,
    @SerializedName("lead_type") val leadType: String = "",
    val status: String = "new",
    @SerializedName("full_name") val fullName: String? = null,
    val phone: String? = null,
    val email: String? = null,
    @SerializedName("project_type") val projectType: String? = null,
    @SerializedName("requested_features") val requestedFeatures: List<String>? = null,
    val timeline: String? = null,
    @SerializedName("consultation_topic") val consultationTopic: String? = null,
    @SerializedName("preferred_contact_channel") val preferredContactChannel: String? = null,
    val description: String? = null,
    @SerializedName("source_service") val sourceService: SourceServiceDto? = null,
    @SerializedName("source_category") val sourceCategory: String? = null,
    @SerializedName("source_path") val sourcePath: String? = null,
    @SerializedName("admin_notes") val adminNotes: String? = null,
    @SerializedName("created_at") val createdAt: String? = null,
    @SerializedName("updated_at") val updatedAt: String? = null
)

data class LeadsPageDto(
    val items: List<LeadDto> = emptyList(),
    val total: Int = 0,
    val page: Int = 1,
    @SerializedName("per_page") val perPage: Int = 20,
    @SerializedName("total_pages") val totalPages: Int = 1
)

data class SummaryDto(
    val total: Int = 0,
    @SerializedName("by_status") val byStatus: Map<String, Int> = emptyMap(),
    @SerializedName("by_type") val byType: Map<String, Int> = emptyMap()
)

object LeadUiMapper {
    val ALL_STATUSES = listOf("new", "contacted", "qualified", "converted", "archived")
    val ALL_TYPES = listOf("project_order", "consultation", "contact")

    fun statusLabel(status: String): String = when (status) {
        "new" -> "جدید"
        "contacted" -> "تماس گرفته شد"
        "qualified" -> "واجد شرایط"
        "converted" -> "تبدیل شده"
        "archived" -> "بایگانی"
        else -> status
    }

    fun statusTextColor(status: String): Int = when (status) {
        "new" -> Color.parseColor("#991325")
        "contacted" -> Color.parseColor("#B45309")
        "qualified" -> Color.parseColor("#000000")
        "converted" -> Color.parseColor("#15803D")
        "archived" -> Color.parseColor("#52525B")
        else -> Color.parseColor("#52525B")
    }

    fun statusBgColor(status: String): Int = when (status) {
        "new" -> Color.parseColor("#FDF2F4")
        "contacted" -> Color.parseColor("#FFFBEB")
        "qualified" -> Color.parseColor("#F1F1F4")
        "converted" -> Color.parseColor("#F0FDF4")
        "archived" -> Color.parseColor("#F1F1F4")
        else -> Color.parseColor("#F1F1F4")
    }

    fun leadTypeLabel(type: String): String = when (type) {
        "project_order" -> "سفارش پروژه"
        "consultation" -> "درخواست مشاوره"
        "contact" -> "پیام تماس"
        else -> type
    }

    fun shortDate(iso: String?): String {
        if (iso.isNullOrBlank()) return "-"
        return if (iso.length >= 16) "${iso.substring(0, 10)} ${iso.substring(11, 16)}" else iso
    }
}
