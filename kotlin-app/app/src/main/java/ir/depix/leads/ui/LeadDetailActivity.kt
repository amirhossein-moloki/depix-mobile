package ir.depix.leads.ui

import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import ir.depix.leads.data.ApiClient
import ir.depix.leads.data.LeadDto
import ir.depix.leads.data.LeadUiMapper

class LeadDetailActivity : AppCompatActivity() {
    private var leadId: Long = 0L
    private var selectedStatus: String = "new"
    private lateinit var contentBox: LinearLayout
    private lateinit var statusChipsRow: LinearLayout
    private lateinit var edtNotes: EditText
    private lateinit var lblFeedback: TextView
    private lateinit var btnSave: Button

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.layoutDirection = View.LAYOUT_DIRECTION_RTL
        leadId = intent.getLongExtra("lead_id", 0L)

        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(UiHelpers.BG_SECONDARY)
        }

        val header = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setBackgroundColor(UiHelpers.BG_PRIMARY)
            val p = UiHelpers.dp(this@LeadDetailActivity, 12)
            setPadding(p, UiHelpers.dp(this@LeadDetailActivity, 10), p, UiHelpers.dp(this@LeadDetailActivity, 10))
        }
        header.addView(UiHelpers.makeLabel(this, "جزئیات درخواست", 17f, UiHelpers.TEXT_PRIMARY, bold = true),
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        val btnBack = UiHelpers.makeButton(this, "بازگشت", UiHelpers.BG_TERTIARY, UiHelpers.TEXT_PRIMARY, 6)
        btnBack.setOnClickListener { finish() }
        header.addView(btnBack)
        root.addView(header)

        val scroll = ScrollView(this)
        contentBox = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val p = UiHelpers.dp(this@LeadDetailActivity, 12)
            setPadding(p, p, p, UiHelpers.dp(this@LeadDetailActivity, 24))
        }
        scroll.addView(contentBox)
        root.addView(scroll, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))

        setContentView(root)
        loadLead()
    }

    private fun loadLead() {
        contentBox.removeAllViews()
        contentBox.addView(UiHelpers.makeLabel(this, "در حال بارگذاری...", 14f, UiHelpers.TEXT_SECONDARY, center = true))
        ApiClient.getLeadDetail(leadId) { res ->
            if (!res.success || res.data == null) {
                contentBox.removeAllViews()
                contentBox.addView(UiHelpers.makeLabel(this, res.errorMessage, 14f, UiHelpers.ERROR, center = true))
                return@getLeadDetail
            }
            renderLead(res.data)
        }
    }

    private fun renderLead(d: LeadDto) {
        contentBox.removeAllViews()
        selectedStatus = d.status
        val phone = d.phone.orEmpty()
        val pref = d.preferredContactChannel.orEmpty().lowercase()

        // Contact Card
        val infoCard = UiHelpers.makeCard(this, 22)
        infoCard.addView(UiHelpers.makeLabel(this, d.fullName ?: "-", 18f, UiHelpers.TEXT_PRIMARY, bold = true))
        infoCard.addView(UiHelpers.makeLabel(this, "${LeadUiMapper.leadTypeLabel(d.leadType)}  •  ${LeadUiMapper.shortDate(d.createdAt)}", 12f, UiHelpers.TEXT_MUTED).apply {
            setPadding(0, 4, 0, UiHelpers.dp(this@LeadDetailActivity, 10))
        })
        infoCard.addView(UiHelpers.makeLabel(this, "تلفن: ${phone.ifEmpty { "-" }}", 14f, UiHelpers.TEXT_PRIMARY))

        if (phone.isNotEmpty()) {
            val actions = LinearLayout(this).apply {
                orientation = LinearLayout.HORIZONTAL
                setPadding(0, UiHelpers.dp(this@LeadDetailActivity, 8), 0, UiHelpers.dp(this@LeadDetailActivity, 8))
            }
            val callPref = pref == "phone" || pref == "call"
            val waPref = pref == "whatsapp"
            val tgPref = pref == "telegram"

            val btnCall = UiHelpers.makeButton(this, "تماس", if (callPref) UiHelpers.BRAND_600 else UiHelpers.SUCCESS_BG, if (callPref) UiHelpers.TEXT_INVERSE else UiHelpers.SUCCESS, 6)
            btnCall.setOnClickListener { openExternal("tel:$phone", "برنامه‌ای برای برقراری تماس پیدا نشد.") }

            val btnWa = UiHelpers.makeButton(this, "واتساپ", if (waPref) UiHelpers.BRAND_600 else UiHelpers.BG_TERTIARY, if (waPref) UiHelpers.TEXT_INVERSE else UiHelpers.TEXT_PRIMARY, 6)
            btnWa.setOnClickListener { openExternal("https://wa.me/${normalizeIntl(phone)}", "امکان باز کردن واتساپ وجود ندارد.") }

            val btnTg = UiHelpers.makeButton(this, "تلگرام", if (tgPref) UiHelpers.BRAND_600 else UiHelpers.BG_TERTIARY, if (tgPref) UiHelpers.TEXT_INVERSE else UiHelpers.TEXT_PRIMARY, 6)
            btnTg.setOnClickListener { openExternal("https://t.me/+${normalizeIntl(phone)}", "امکان باز کردن تلگرام وجود ندارد.") }

            actions.addView(btnCall, LinearLayout.LayoutParams(0, UiHelpers.dp(this, 34), 1f).apply { marginEnd = UiHelpers.dp(this@LeadDetailActivity, 6) })
            actions.addView(btnWa, LinearLayout.LayoutParams(0, UiHelpers.dp(this, 34), 1f).apply { marginEnd = UiHelpers.dp(this@LeadDetailActivity, 6) })
            actions.addView(btnTg, LinearLayout.LayoutParams(0, UiHelpers.dp(this, 34), 1f))
            infoCard.addView(actions)
        }
        infoCard.addView(UiHelpers.makeLabel(this, "ایمیل: ${d.email ?: "-"}", 13f, UiHelpers.TEXT_SECONDARY))
        infoCard.addView(UiHelpers.makeLabel(this, "کانال ترجیحی: ${d.preferredContactChannel ?: "-"}", 13f, UiHelpers.TEXT_SECONDARY))
        contentBox.addView(infoCard, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
            bottomMargin = UiHelpers.dp(this@LeadDetailActivity, 12)
        })

        // Details Card
        val bodyCard = UiHelpers.makeCard(this, 22)
        bodyCard.addView(UiHelpers.makeLabel(this, "نوع پروژه: ${d.projectType ?: "-"}  |  زمان‌بندی: ${d.timeline ?: "-"}", 13f, UiHelpers.TEXT_PRIMARY))
        bodyCard.addView(UiHelpers.makeLabel(this, "موضوع مشاوره: ${d.consultationTopic ?: "-"}", 13f, UiHelpers.TEXT_SECONDARY))
        val feats = d.requestedFeatures?.joinToString("، ")?.ifBlank { "-" } ?: "-"
        bodyCard.addView(UiHelpers.makeLabel(this, "امکانات درخواستی: $feats", 13f, UiHelpers.TEXT_SECONDARY))
        bodyCard.addView(UiHelpers.makeLabel(this, "توضیحات: ${d.description ?: "-"}", 13f, UiHelpers.TEXT_PRIMARY).apply {
            setPadding(0, UiHelpers.dp(this@LeadDetailActivity, 6), 0, UiHelpers.dp(this@LeadDetailActivity, 6))
        })
        bodyCard.addView(UiHelpers.makeLabel(this, "مبدأ: ${d.sourceService?.name ?: "-"} (${d.sourcePath ?: "-"})", 12f, UiHelpers.TEXT_MUTED))
        contentBox.addView(bodyCard, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
            bottomMargin = UiHelpers.dp(this@LeadDetailActivity, 12)
        })

        // Edit Card
        val editCard = UiHelpers.makeCard(this, 22)
        editCard.addView(UiHelpers.makeLabel(this, "تغییر وضعیت و یادداشت ادمین", 15f, UiHelpers.TEXT_PRIMARY, bold = true))
        statusChipsRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        editCard.addView(HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            setPadding(0, UiHelpers.dp(this@LeadDetailActivity, 10), 0, UiHelpers.dp(this@LeadDetailActivity, 10))
            addView(statusChipsRow)
        })
        renderStatusChips()

        edtNotes = UiHelpers.makeInput(this, "یادداشت ادمین...").apply {
            setText(d.adminNotes.orEmpty())
            gravity = Gravity.RIGHT or Gravity.TOP
            isSingleLine = false
            minLines = 3
        }
        editCard.addView(edtNotes, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 96)).apply {
            bottomMargin = UiHelpers.dp(this@LeadDetailActivity, 8)
        })

        lblFeedback = UiHelpers.makeLabel(this, "", 12f, UiHelpers.SUCCESS).apply { visibility = View.GONE }
        editCard.addView(lblFeedback, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
            bottomMargin = UiHelpers.dp(this@LeadDetailActivity, 8)
        })

        btnSave = UiHelpers.makeButton(this, "ذخیره تغییرات", UiHelpers.BRAND_600, UiHelpers.TEXT_INVERSE, 12)
        btnSave.setOnClickListener { saveChanges() }
        editCard.addView(btnSave, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 44)))
        contentBox.addView(editCard)
    }

    private fun renderStatusChips() {
        statusChipsRow.removeAllViews()
        for (st in LeadUiMapper.ALL_STATUSES) {
            val active = st == selectedStatus
            val btn = UiHelpers.makeButton(
                this, LeadUiMapper.statusLabel(st),
                if (active) UiHelpers.BRAND_600 else UiHelpers.BG_TERTIARY,
                if (active) UiHelpers.TEXT_INVERSE else UiHelpers.TEXT_SECONDARY,
                999
            )
            btn.setOnClickListener {
                selectedStatus = st
                renderStatusChips()
            }
            statusChipsRow.addView(btn, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, UiHelpers.dp(this, 32)).apply {
                marginEnd = UiHelpers.dp(this@LeadDetailActivity, 6)
            })
        }
    }

    private fun saveChanges() {
        btnSave.isEnabled = false
        btnSave.text = "در حال ذخیره..."
        lblFeedback.visibility = View.GONE

        ApiClient.patchLead(leadId, selectedStatus, edtNotes.text.toString().trim()) { res ->
            btnSave.isEnabled = true
            btnSave.text = "ذخیره تغییرات"
            if (res.success) {
                lblFeedback.setTextColor(UiHelpers.SUCCESS)
                lblFeedback.text = "تغییرات با موفقیت ذخیره شد."
            } else {
                lblFeedback.setTextColor(UiHelpers.ERROR)
                lblFeedback.text = res.errorMessage
            }
            lblFeedback.visibility = View.VISIBLE
        }
    }

    private fun openExternal(url: String, errorMsg: String) {
        try {
            startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
        } catch (_: Exception) {
            if (::lblFeedback.isInitialized) {
                lblFeedback.setTextColor(UiHelpers.ERROR)
                lblFeedback.text = errorMsg
                lblFeedback.visibility = View.VISIBLE
            }
        }
    }

    private fun normalizeIntl(phone: String): String {
        val clean = phone.trim().replace(" ", "").replace("-", "").replace("+", "")
        return if (clean.startsWith("0") && clean.length > 1) "98${clean.substring(1)}" else clean
    }
}
