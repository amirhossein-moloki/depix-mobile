package ir.depix.leads.ui

import android.Manifest
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.view.View
import android.widget.Button
import android.widget.EditText
import android.widget.HorizontalScrollView
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import androidx.appcompat.app.AppCompatActivity
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.swiperefreshlayout.widget.SwipeRefreshLayout
import com.google.firebase.FirebaseApp
import com.google.firebase.messaging.FirebaseMessaging
import ir.depix.leads.DepixApp
import ir.depix.leads.data.ApiClient
import ir.depix.leads.data.AuthStore
import ir.depix.leads.data.LeadDto
import ir.depix.leads.data.LeadUiMapper

class MainActivity : AppCompatActivity() {
    private lateinit var summaryRow: LinearLayout
    private lateinit var statusChipsRow: LinearLayout
    private lateinit var typeChipsRow: LinearLayout
    private lateinit var edtSearch: EditText
    private lateinit var swipeRefresh: SwipeRefreshLayout
    private lateinit var listContainer: LinearLayout
    private lateinit var lblMsg: TextView

    private var currentPage = 1
    private var totalPages = 1
    private var selectedStatus = ""
    private var selectedType = ""
    private var searchQuery = ""
    private val items = mutableListOf<LeadDto>()

    private val pushReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            refreshAll()
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.decorView.layoutDirection = View.LAYOUT_DIRECTION_RTL

        if (!AuthStore.isLoggedIn()) {
            goToLogin()
            return
        }

        buildUI()
        requestNotificationPermission()
        syncFcmToken()
        refreshAll()
        handleNotificationIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleNotificationIntent(intent)
    }

    override fun onStart() {
        super.onStart()
        val filter = IntentFilter(DepixApp.ACTION_REFRESH_LEADS)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(pushReceiver, filter, RECEIVER_NOT_EXPORTED)
        } else {
            @Suppress("DEPRECATION")
            registerReceiver(pushReceiver, filter)
        }
    }

    override fun onStop() {
        super.onStop()
        try { unregisterReceiver(pushReceiver) } catch (_: Exception) { }
    }

    override fun onResume() {
        super.onResume()
        if (AuthStore.isLoggedIn()) {
            refreshAll()
        }
    }

    private fun handleNotificationIntent(inIntent: Intent?) {
        val id = inIntent?.getStringExtra("lead_id")?.toLongOrNull() ?: return
        inIntent.removeExtra("lead_id")
        if (id > 0L && AuthStore.isLoggedIn()) {
            openDetail(id)
        }
    }

    private fun requestNotificationPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (ContextCompat.checkSelfPermission(this, Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED) {
                ActivityCompat.requestPermissions(this, arrayOf(Manifest.permission.POST_NOTIFICATIONS), 101)
            }
        }
    }

    private fun syncFcmToken() {
        try {
            if (FirebaseApp.getApps(this).isNotEmpty()) {
                FirebaseMessaging.getInstance().token.addOnSuccessListener { token ->
                    if (!token.isNullOrBlank()) {
                        AuthStore.saveFcmToken(token)
                        ApiClient.registerFcmToken(token)
                    }
                }
            }
        } catch (_: Exception) { }
    }

    private fun buildUI() {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(UiHelpers.BG_SECONDARY)
        }

        // Header
        val header = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setBackgroundColor(UiHelpers.BG_PRIMARY)
            val p = UiHelpers.dp(this@MainActivity, 12)
            setPadding(p, UiHelpers.dp(this@MainActivity, 10), p, UiHelpers.dp(this@MainActivity, 10))
        }
        header.addView(UiHelpers.makeLabel(this, "درخواست‌های Depix", 18f, UiHelpers.TEXT_PRIMARY, bold = true),
            LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
        val btnRefresh = UiHelpers.makeButton(this, "بروزرسانی", UiHelpers.BG_TERTIARY, UiHelpers.TEXT_PRIMARY, 6)
        btnRefresh.setOnClickListener { refreshAll() }
        header.addView(btnRefresh, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, UiHelpers.dp(this, 34)).apply {
            marginEnd = UiHelpers.dp(this@MainActivity, 6)
        })
        val btnLogout = UiHelpers.makeButton(this, "خروج", UiHelpers.BG_TERTIARY, UiHelpers.BRAND_600, 6)
        btnLogout.setOnClickListener { doLogout() }
        header.addView(btnLogout, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, UiHelpers.dp(this, 34)))
        root.addView(header)

        // Summary Row
        summaryRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            val p = UiHelpers.dp(this@MainActivity, 12)
            setPadding(p, UiHelpers.dp(this@MainActivity, 8), p, UiHelpers.dp(this@MainActivity, 4))
        }
        root.addView(summaryRow)

        // Search Row
        val searchRow = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            val p = UiHelpers.dp(this@MainActivity, 12)
            setPadding(p, UiHelpers.dp(this@MainActivity, 4), p, UiHelpers.dp(this@MainActivity, 4))
        }
        edtSearch = UiHelpers.makeInput(this, "جستجو در نام، تلفن، ایمیل...").apply { isSingleLine = true }
        searchRow.addView(edtSearch, LinearLayout.LayoutParams(0, UiHelpers.dp(this, 44), 1f).apply {
            marginEnd = UiHelpers.dp(this@MainActivity, 8)
        })
        val btnSearch = UiHelpers.makeButton(this, "جستجو", UiHelpers.SURFACE_INVERSE, UiHelpers.TEXT_INVERSE, 12)
        btnSearch.setOnClickListener {
            searchQuery = edtSearch.text.toString().trim()
            currentPage = 1
            items.clear()
            loadLeads()
        }
        searchRow.addView(btnSearch, LinearLayout.LayoutParams(UiHelpers.dp(this, 68), UiHelpers.dp(this, 44)))
        root.addView(searchRow)

        // Status Filter Chips
        statusChipsRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        root.addView(HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            setPadding(UiHelpers.dp(this@MainActivity, 12), UiHelpers.dp(this@MainActivity, 4), UiHelpers.dp(this@MainActivity, 12), UiHelpers.dp(this@MainActivity, 4))
            addView(statusChipsRow)
        })
        renderStatusChips()

        // Type Filter Chips
        typeChipsRow = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
        root.addView(HorizontalScrollView(this).apply {
            isHorizontalScrollBarEnabled = false
            setPadding(UiHelpers.dp(this@MainActivity, 12), UiHelpers.dp(this@MainActivity, 2), UiHelpers.dp(this@MainActivity, 12), UiHelpers.dp(this@MainActivity, 6))
            addView(typeChipsRow)
        })
        renderTypeChips()

        lblMsg = UiHelpers.makeLabel(this, "", 13f, UiHelpers.TEXT_SECONDARY, center = true).apply {
            visibility = View.GONE
            setPadding(16, 24, 16, 24)
        }
        root.addView(lblMsg)

        // SwipeRefresh + List
        swipeRefresh = SwipeRefreshLayout(this).apply {
            setColorSchemeColors(UiHelpers.BRAND_600)
            setOnRefreshListener { refreshAll() }
        }
        val scroll = ScrollView(this)
        listContainer = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            val p = UiHelpers.dp(this@MainActivity, 12)
            setPadding(p, UiHelpers.dp(this@MainActivity, 4), p, UiHelpers.dp(this@MainActivity, 16))
        }
        scroll.addView(listContainer)
        swipeRefresh.addView(scroll)
        root.addView(swipeRefresh, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, 0, 1f))

        setContentView(root)
    }

    private fun renderStatusChips() {
        statusChipsRow.removeAllViews()
        val opts = listOf("" to "همه") + LeadUiMapper.ALL_STATUSES.map { it to LeadUiMapper.statusLabel(it) }
        for ((key, label) in opts) {
            val active = key == selectedStatus
            val btn = UiHelpers.makeButton(
                this, label,
                if (active) UiHelpers.BRAND_600 else UiHelpers.BG_PRIMARY,
                if (active) UiHelpers.TEXT_INVERSE else UiHelpers.TEXT_SECONDARY,
                999,
                if (active) UiHelpers.BRAND_600 else UiHelpers.BORDER_SUBTLE,
                if (active) 0 else 1
            )
            btn.setOnClickListener {
                selectedStatus = key
                renderStatusChips()
                currentPage = 1
                items.clear()
                loadLeads()
            }
            statusChipsRow.addView(btn, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, UiHelpers.dp(this, 32)).apply {
                marginEnd = UiHelpers.dp(this@MainActivity, 6)
            })
        }
    }

    private fun renderTypeChips() {
        typeChipsRow.removeAllViews()
        val opts = listOf("" to "همه نوع‌ها") + LeadUiMapper.ALL_TYPES.map { it to LeadUiMapper.leadTypeLabel(it) }
        for ((key, label) in opts) {
            val active = key == selectedType
            val btn = UiHelpers.makeButton(
                this, label,
                if (active) UiHelpers.SURFACE_INVERSE else UiHelpers.BG_PRIMARY,
                if (active) UiHelpers.TEXT_INVERSE else UiHelpers.TEXT_SECONDARY,
                999,
                if (active) UiHelpers.SURFACE_INVERSE else UiHelpers.BORDER_SUBTLE,
                if (active) 0 else 1
            )
            btn.setOnClickListener {
                selectedType = key
                renderTypeChips()
                currentPage = 1
                items.clear()
                loadLeads()
            }
            typeChipsRow.addView(btn, LinearLayout.LayoutParams(LinearLayout.LayoutParams.WRAP_CONTENT, UiHelpers.dp(this, 30)).apply {
                marginEnd = UiHelpers.dp(this@MainActivity, 6)
            })
        }
    }

    private fun refreshAll() {
        loadSummary()
        currentPage = 1
        items.clear()
        loadLeads()
    }

    private fun loadSummary() {
        ApiClient.getSummary { res ->
            if (res.sessionExpired) { goToLogin(); return@getSummary }
            val s = res.data ?: return@getSummary
            summaryRow.removeAllViews()
            val cards = listOf(
                Triple("کل", s.total, UiHelpers.TEXT_PRIMARY),
                Triple("جدید", s.byStatus["new"] ?: 0, UiHelpers.BRAND_600),
                Triple("در تماس", s.byStatus["contacted"] ?: 0, UiHelpers.WARNING),
                Triple("تبدیل", s.byStatus["converted"] ?: 0, UiHelpers.SUCCESS)
            )
            cards.forEachIndexed { idx, (cap, valInt, color) ->
                val box = UiHelpers.makeCard(this, 12).apply {
                    setPadding(4, UiHelpers.dp(this@MainActivity, 6), 4, UiHelpers.dp(this@MainActivity, 6))
                    addView(UiHelpers.makeLabel(this@MainActivity, valInt.toString(), 17f, color, bold = true, center = true))
                    addView(UiHelpers.makeLabel(this@MainActivity, cap, 11f, UiHelpers.TEXT_SECONDARY, center = true))
                }
                summaryRow.addView(box, LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f).apply {
                    if (idx < cards.lastIndex) marginEnd = UiHelpers.dp(this@MainActivity, 6)
                })
            }
        }
    }

    private fun loadLeads() {
        if (currentPage == 1 && items.isEmpty()) {
            lblMsg.text = "در حال دریافت درخواست‌ها..."
            lblMsg.visibility = View.VISIBLE
        }
        ApiClient.getLeads(currentPage, 20, selectedStatus, selectedType, searchQuery) { res ->
            swipeRefresh.isRefreshing = false
            if (res.sessionExpired) { goToLogin(); return@getLeads }
            if (!res.success || res.data == null) {
                lblMsg.text = res.errorMessage
                lblMsg.visibility = View.VISIBLE
                return@getLeads
            }
            totalPages = res.data.totalPages
            items.addAll(res.data.items)
            renderList()
        }
    }

    private fun renderList() {
        listContainer.removeAllViews()
        if (items.isEmpty()) {
            lblMsg.text = "درخواستی با این فیلتر یافت نشد."
            lblMsg.visibility = View.VISIBLE
            return
        }
        lblMsg.visibility = View.GONE

        for (lead in items) {
            val card = UiHelpers.makeCard(this, 22).apply {
                setOnClickListener { openDetail(lead.id) }
            }
            val top = LinearLayout(this).apply { orientation = LinearLayout.HORIZONTAL }
            top.addView(UiHelpers.makeLabel(this, lead.fullName ?: "بدون نام", 15f, UiHelpers.TEXT_PRIMARY, bold = true),
                LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f))
            val badge = UiHelpers.makeLabel(this, LeadUiMapper.statusLabel(lead.status), 11f, LeadUiMapper.statusTextColor(lead.status), bold = true, center = true).apply {
                background = UiHelpers.roundedBg(this@MainActivity, LeadUiMapper.statusBgColor(lead.status), radiusDp = 999)
                setPadding(UiHelpers.dp(this@MainActivity, 10), UiHelpers.dp(this@MainActivity, 3), UiHelpers.dp(this@MainActivity, 10), UiHelpers.dp(this@MainActivity, 3))
            }
            top.addView(badge)
            card.addView(top)

            val sub = "${LeadUiMapper.leadTypeLabel(lead.leadType)}  •  ${lead.phone ?: "-"}"
            card.addView(UiHelpers.makeLabel(this, sub, 13f, UiHelpers.TEXT_SECONDARY).apply {
                setPadding(0, UiHelpers.dp(this@MainActivity, 6), 0, UiHelpers.dp(this@MainActivity, 2))
            })

            val snippet = lead.projectType ?: lead.consultationTopic ?: lead.description ?: ""
            if (snippet.isNotBlank()) {
                card.addView(UiHelpers.makeLabel(this, snippet, 12f, UiHelpers.TEXT_MUTED).apply { maxLines = 1 })
            }
            card.addView(UiHelpers.makeLabel(this, LeadUiMapper.shortDate(lead.createdAt), 11f, UiHelpers.TEXT_MUTED).apply {
                setPadding(0, UiHelpers.dp(this@MainActivity, 4), 0, 0)
            })

            listContainer.addView(card, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, LinearLayout.LayoutParams.WRAP_CONTENT).apply {
                bottomMargin = UiHelpers.dp(this@MainActivity, 10)
            })
        }

        if (currentPage < totalPages) {
            val btnMore = UiHelpers.makeButton(this, "نمایش بیشتر", UiHelpers.BG_PRIMARY, UiHelpers.BRAND_600, 12, UiHelpers.BRAND_600, 1)
            btnMore.setOnClickListener {
                currentPage++
                loadLeads()
            }
            listContainer.addView(btnMore, LinearLayout.LayoutParams(LinearLayout.LayoutParams.MATCH_PARENT, UiHelpers.dp(this, 44)))
        }
    }

    private fun openDetail(leadId: Long) {
        startActivity(Intent(this, LeadDetailActivity::class.java).putExtra("lead_id", leadId))
    }

    private fun doLogout() {
        ApiClient.logout { goToLogin() }
    }

    private fun goToLogin() {
        startActivity(Intent(this, LoginActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TASK
        })
        finish()
    }
}
