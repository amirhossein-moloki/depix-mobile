B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private LoginPage As B4XPageLogin
	Private DetailPage As B4XPageLeadDetail
	Private rp As RuntimePermissions

	Private SvLeads As ScrollView
	Private PnlSummary As B4XView
	Private EdtSearch As EditText
	Private PnlFilters As B4XView
	Private PnlTypeFilters As B4XView
	Private LblStatusMsg As B4XView

	Private CurrentPage As Int = 1
	Private TotalPages As Int = 1
	Private CurrentStatus As String = ""
	Private CurrentType As String = ""
	Private CurrentQuery As String = ""
	Private ItemsList As List
	Private PendingLeadId As String = ""
End Sub

Public Sub Initialize
	ItemsList.Initialize
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Theme.COLOR_BG_SECONDARY
	B4XPages.SetTitle(Me, "درخواست‌های مشتریان")

	LoginPage.Initialize
	B4XPages.AddPage("LoginPage", LoginPage)
	DetailPage.Initialize
	B4XPages.AddPage("DetailPage", DetailPage)

	BuildUI
	RequestNotificationPermission
	CallSubDelayed(FirebaseMessaging, "SubscribeToTopics")

	If AuthStore.IsLoggedIn = False Then
		B4XPages.ShowPageAndRemovePreviousPages("LoginPage")
		Return
	End If

	LoadInitialData
End Sub

Private Sub RequestNotificationPermission
	Dim p As Phone
	If p.SdkVersion >= 33 Then
		rp.CheckAndRequest("android.permission.POST_NOTIFICATIONS")
	End If
End Sub

Private Sub BuildUI
	Dim w As Int = Root.Width
	Dim y As Int = 0

	' هدر بالای صفحه
	Dim pnlHeader As B4XView = xui.CreatePanel("")
	pnlHeader.Color = Theme.COLOR_BG_PRIMARY
	Root.AddView(pnlHeader, 0, y, w, 58dip)
	Dim lblHeader As B4XView = Theme.MakeLabel("درخواست‌های Depix", 18, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlHeader.AddView(lblHeader, 168dip, 8dip, w - 184dip, 42dip)

	Dim btnLogout As Button
	btnLogout.Initialize("BtnLogout")
	btnLogout.Text = "خروج"
	Theme.StyleButton(btnLogout, Theme.COLOR_BG_TERTIARY, Theme.COLOR_BRAND_600, Theme.RADIUS_SM)
	pnlHeader.AddView(btnLogout, 12dip, 12dip, 64dip, 34dip)

	Dim btnRefresh As Button
	btnRefresh.Initialize("BtnRefresh")
	btnRefresh.Text = "بروزرسانی"
	Theme.StyleButton(btnRefresh, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_PRIMARY, Theme.RADIUS_SM)
	pnlHeader.AddView(btnRefresh, 82dip, 12dip, 78dip, 34dip)
	y = y + 58dip

	' نوار آمار خلاصه
	PnlSummary = xui.CreatePanel("")
	PnlSummary.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(PnlSummary, 0, y, w, 74dip)
	y = y + 74dip

	' جستجو
	Dim pnlSearch As B4XView = xui.CreatePanel("")
	pnlSearch.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(pnlSearch, 0, y, w, 54dip)
	EdtSearch.Initialize("EdtSearch")
	EdtSearch.Hint = "جستجو در نام، تلفن، ایمیل..."
	EdtSearch.SingleLine = True
	Theme.StyleInput(EdtSearch)
	pnlSearch.AddView(EdtSearch, 82dip, 4dip, w - 98dip, 44dip)

	Dim btnSearch As Button
	btnSearch.Initialize("BtnSearch")
	btnSearch.Text = "جستجو"
	Theme.StyleButton(btnSearch, Theme.COLOR_SURFACE_INVERSE, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD)
	pnlSearch.AddView(btnSearch, 12dip, 4dip, 64dip, 44dip)
	y = y + 54dip

	' چیپ‌های فیلتر وضعیت
	PnlFilters = xui.CreatePanel("")
	PnlFilters.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(PnlFilters, 0, y, w, 44dip)
	BuildFilterChips
	y = y + 44dip

	' چیپ‌های فیلتر نوع درخواست
	PnlTypeFilters = xui.CreatePanel("")
	PnlTypeFilters.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(PnlTypeFilters, 0, y, w, 42dip)
	BuildTypeChips
	y = y + 42dip

	LblStatusMsg = Theme.MakeLabel("", 13, Theme.COLOR_TEXT_SECONDARY, False, False)
	LblStatusMsg.Visible = False
	Root.AddView(LblStatusMsg, 16dip, y + 12dip, w - 32dip, 32dip)

	SvLeads.Initialize(500dip)
	SvLeads.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(SvLeads, 0, y, w, Root.Height - y)
End Sub

Private Sub BuildFilterChips
	PnlFilters.RemoveAllViews
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlFilters.AddView(hsv, 0, 0, PnlFilters.Width, 46dip)

	Dim filters As List
	filters.Initialize
	filters.Add(CreateMap("key": "", "label": "همه"))
	For Each st As String In Models.AllStatuses
		filters.Add(CreateMap("key": st, "label": Models.StatusLabel(st)))
	Next

	Dim x As Int = 12dip
	For Each f As Map In filters
		Dim key As String = f.Get("key")
		Dim lbl As String = f.Get("label")
		Dim btn As Button
		btn.Initialize("BtnFilterChip")
		btn.Tag = key
		btn.Text = lbl
		Dim active As Boolean = (key = CurrentStatus)
		If active Then
			Theme.StyleButton(btn, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL)
		Else
			Theme.StyleButton(btn, Theme.COLOR_BG_PRIMARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL)
			Dim xv As B4XView = btn
			xv.SetColorAndBorder(Theme.COLOR_BG_PRIMARY, 1dip, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_FULL)
		End If
		Dim bw As Int = Max(68dip, lbl.Length * 10dip + 24dip)
		hsv.Panel.AddView(btn, x, 6dip, bw, 34dip)
		x = x + bw + 8dip
	Next
	hsv.Panel.Width = x + 12dip
End Sub

Private Sub BuildTypeChips
	PnlTypeFilters.RemoveAllViews
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlTypeFilters.AddView(hsv, 0, 0, PnlTypeFilters.Width, 42dip)

	Dim filters As List
	filters.Initialize
	filters.Add(CreateMap("key": "", "label": "همه نوع‌ها"))
	For Each lt As String In Models.AllLeadTypes
		filters.Add(CreateMap("key": lt, "label": Models.LeadTypeLabel(lt)))
	Next

	Dim x As Int = 12dip
	For Each f As Map In filters
		Dim key As String = f.Get("key")
		Dim lbl As String = f.Get("label")
		Dim btn As Button
		btn.Initialize("BtnTypeChip")
		btn.Tag = key
		btn.Text = lbl
		Dim active As Boolean = (key = CurrentType)
		If active Then
			Theme.StyleButton(btn, Theme.COLOR_SURFACE_INVERSE, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL)
		Else
			Theme.StyleButton(btn, Theme.COLOR_BG_PRIMARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL)
			Dim xv As B4XView = btn
			xv.SetColorAndBorder(Theme.COLOR_BG_PRIMARY, 1dip, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_FULL)
		End If
		Dim bw As Int = Max(76dip, lbl.Length * 9dip + 24dip)
		hsv.Panel.AddView(btn, x, 4dip, bw, 32dip)
		x = x + bw + 8dip
	Next
	hsv.Panel.Width = x + 12dip
End Sub

Public Sub LoadInitialData
	LoadSummary
	CurrentPage = 1
	ItemsList.Clear
	LoadLeads(True)
	If PendingLeadId <> "" Then
		Dim idToOpen As String = PendingLeadId
		PendingLeadId = ""
		OpenLeadDetail(idToOpen)
	End If
End Sub

Public Sub RefreshFromPush
	LoadSummary
	CurrentPage = 1
	ItemsList.Clear
	LoadLeads(True)
End Sub

Public Sub OpenLeadFromNotification(leadId As String)
	If AuthStore.IsLoggedIn = False Then
		PendingLeadId = leadId
		Return
	End If
	OpenLeadDetail(leadId)
End Sub

Private Sub OpenLeadDetail(leadId As String)
	B4XPages.ShowPage("DetailPage")
	DetailPage.LoadLead(leadId)
End Sub

Private Sub LoadSummary
	Wait For (ApiClient.GetSummary) Complete (res As ApiResult)
	If res.Success = False Or res.Data.IsInitialized = False Then Return
	PnlSummary.RemoveAllViews

	Dim byStatus As Map = res.Data.Get("by_status")
	Dim cards As List
	cards.Initialize
	cards.Add(CreateMap("label": "کل", "val": Models.SafeInt(res.Data, "total", 0), "color": Theme.COLOR_TEXT_PRIMARY))
	cards.Add(CreateMap("label": "جدید", "val": Models.SafeInt(byStatus, "new", 0), "color": Theme.COLOR_BRAND_600))
	cards.Add(CreateMap("label": "در تماس", "val": Models.SafeInt(byStatus, "contacted", 0), "color": Theme.COLOR_WARNING))
	cards.Add(CreateMap("label": "تبدیل", "val": Models.SafeInt(byStatus, "converted", 0), "color": Theme.COLOR_SUCCESS))

	Dim w As Int = PnlSummary.Width
	Dim gap As Int = 8dip
	Dim cw As Int = (w - 24dip - (gap * 3)) / 4
	Dim x As Int = 12dip

	For Each c As Map In cards
		Dim pnl As B4XView = xui.CreatePanel("")
		PnlSummary.AddView(pnl, x, 6dip, cw, 62dip)
		Theme.StyleCard(pnl, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_MD)

		Dim lblVal As B4XView = Theme.MakeLabel(c.Get("val"), 18, c.Get("color"), True, False)
		pnl.AddView(lblVal, 4dip, 6dip, cw - 8dip, 28dip)
		Dim lblCap As B4XView = Theme.MakeLabel(c.Get("label"), 11, Theme.COLOR_TEXT_SECONDARY, False, False)
		pnl.AddView(lblCap, 4dip, 34dip, cw - 8dip, 22dip)
		x = x + cw + gap
	Next
End Sub

Private Sub LoadLeads(reset As Boolean)
	If reset Then
		LblStatusMsg.Text = "در حال دریافت درخواست‌ها..."
		LblStatusMsg.Visible = True
		SvLeads.Panel.RemoveAllViews
	End If

	Wait For (ApiClient.GetLeads(CurrentPage, 20, CurrentStatus, CurrentType, CurrentQuery)) Complete (res As ApiResult)
	If res.Success = False Then
		LblStatusMsg.Text = res.ErrorMessage
		LblStatusMsg.Visible = True
		Return
	End If

	TotalPages = Models.SafeInt(res.Data, "total_pages", 1)
	Dim newItems As List = res.Data.Get("items")
	If newItems.IsInitialized Then
		For Each item As Map In newItems
			ItemsList.Add(item)
		Next
	End If

	RenderLeadsList
End Sub

Private Sub RenderLeadsList
	SvLeads.Panel.RemoveAllViews
	If ItemsList.Size = 0 Then
		LblStatusMsg.Text = "درخواستی با این فیلتر یافت نشد."
		LblStatusMsg.Visible = True
		Return
	End If
	LblStatusMsg.Visible = False

	Dim w As Int = SvLeads.Width
	Dim pad As Int = 12dip
	Dim cardW As Int = w - (pad * 2)
	Dim y As Int = 8dip

	For Each item As Map In ItemsList
		Dim cardH As Int = 116dip
		Dim pnl As B4XView = xui.CreatePanel("LeadCard")
		pnl.Tag = Models.SafeStr(item, "id", "")
		SvLeads.Panel.AddView(pnl, pad, y, cardW, cardH)
		Theme.StyleCard(pnl, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

		Dim st As String = Models.SafeStr(item, "status", "new")
		Dim badge As B4XView = Theme.MakeLabel(Models.StatusLabel(st), 11, Models.StatusTextColor(st), True, False)
		badge.SetColorAndBorder(Models.StatusBgColor(st), 0, Models.StatusBgColor(st), Theme.RADIUS_FULL)
		pnl.AddView(badge, 14dip, 14dip, 86dip, 24dip)

		Dim lblName As B4XView = Theme.MakeLabel(Models.SafeStr(item, "full_name", "بدون نام"), 15, Theme.COLOR_TEXT_PRIMARY, True, True)
		pnl.AddView(lblName, 108dip, 12dip, cardW - 124dip, 26dip)

		Dim leadTypeStr As String = Models.LeadTypeLabel(Models.SafeStr(item, "lead_type", ""))
		Dim phoneStr As String = Models.SafeStr(item, "phone", "-")
		Dim lblSub As B4XView = Theme.MakeLabel(leadTypeStr & "  •  " & phoneStr, 13, Theme.COLOR_TEXT_SECONDARY, False, True)
		pnl.AddView(lblSub, 16dip, 44dip, cardW - 32dip, 22dip)

		Dim snippet As String = Models.SafeStr(item, "project_type", "")
		If snippet = "" Then snippet = Models.SafeStr(item, "consultation_topic", "")
		If snippet = "" Then snippet = Models.SafeStr(item, "description", "")
		Dim lblDesc As B4XView = Theme.MakeLabel(snippet, 12, Theme.COLOR_TEXT_MUTED, False, True)
		pnl.AddView(lblDesc, 16dip, 70dip, cardW - 32dip, 20dip)

		Dim lblDate As B4XView = Theme.MakeLabel(Models.FormatShortDate(Models.SafeStr(item, "created_at", "")), 11, Theme.COLOR_TEXT_MUTED, False, True)
		pnl.AddView(lblDate, 16dip, 90dip, cardW - 32dip, 18dip)

		y = y + cardH + 10dip
	Next

	If CurrentPage < TotalPages Then
		Dim btnMore As Button
		btnMore.Initialize("BtnLoadMore")
		btnMore.Text = "نمایش بیشتر"
		Theme.StyleButton(btnMore, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BRAND_600, Theme.RADIUS_MD)
		Dim xv As B4XView = btnMore
		xv.SetColorAndBorder(Theme.COLOR_BG_PRIMARY, 1dip, Theme.COLOR_BRAND_600, Theme.RADIUS_MD)
		SvLeads.Panel.AddView(btnMore, pad, y, cardW, 44dip)
		y = y + 54dip
	End If

	SvLeads.Panel.Height = y + 16dip
End Sub

Private Sub LeadCard_Click
	Dim pnl As B4XView = Sender
	Dim leadId As String = pnl.Tag
	If leadId <> "" Then OpenLeadDetail(leadId)
End Sub

Private Sub BtnFilterChip_Click
	Dim btn As Button = Sender
	CurrentStatus = btn.Tag
	BuildFilterChips
	CurrentPage = 1
	ItemsList.Clear
	LoadLeads(True)
End Sub

Private Sub BtnTypeChip_Click
	Dim btn As Button = Sender
	CurrentType = btn.Tag
	BuildTypeChips
	CurrentPage = 1
	ItemsList.Clear
	LoadLeads(True)
End Sub

Private Sub BtnRefresh_Click
	RefreshFromPush
End Sub

Private Sub BtnSearch_Click
	CurrentQuery = EdtSearch.Text.Trim
	CurrentPage = 1
	ItemsList.Clear
	LoadLeads(True)
End Sub

Private Sub BtnLoadMore_Click
	CurrentPage = CurrentPage + 1
	LoadLeads(False)
End Sub

Private Sub BtnLogout_Click
	Wait For (ApiClient.Logout) Complete (res As ApiResult)
	B4XPages.ShowPageAndRemovePreviousPages("LoginPage")
End Sub
