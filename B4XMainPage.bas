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

	Private PnlContent As B4XView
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
	Private LastSummary As Map
	Private PendingLeadId As String = ""
	Private LastW As Int
	Private LastH As Int
	Private PushInitialized As Boolean = False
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

	BuildUI(GetPageWidth, GetPageHeight)

	If AuthStore.IsLoggedIn = False Then
		PnlContent.Visible = False
		CallSubDelayed(Me, "CheckStartupNavigation")
	Else
		PnlContent.Visible = True
		CallSubDelayed(Me, "LoadInitialData")
	End If
End Sub

Private Sub CheckStartupNavigation
	If AuthStore.IsLoggedIn = False Then
		B4XPages.ShowPageAndRemovePreviousPages("LoginPage")
	End If
End Sub

Public Sub HandleSessionExpired
	ItemsList.Clear
	Dim emptyMap As Map
	LastSummary = emptyMap
	If PnlContent.IsInitialized Then PnlContent.Visible = False
	B4XPages.ShowPageAndRemovePreviousPages("LoginPage")
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Width <= 0 Or Height <= 0 Then Return
	If Width = LastW And Height = LastH Then Return
	Dim savedQuery As String = ""
	Dim wasVisible As Boolean = True
	If EdtSearch.IsInitialized Then savedQuery = EdtSearch.Text
	If PnlContent.IsInitialized Then wasVisible = PnlContent.Visible
	BuildUI(Width, Height)
	EdtSearch.Text = savedQuery
	PnlContent.Visible = wasVisible
	If LastSummary.IsInitialized Then RenderSummary(LastSummary)
	If ItemsList.Size > 0 Then RenderLeadsList
End Sub

Private Sub GetPageWidth As Int
	If Root.Width > 0 Then Return Root.Width
	Return 100%x
End Sub

Private Sub GetPageHeight As Int
	If Root.Height > 0 Then Return Root.Height
	Return 100%y
End Sub

Private Sub InitPushOnce
	If PushInitialized Then Return
	PushInitialized = True
	RequestNotificationPermission
	CallSubDelayed(FirebaseMessaging, "SubscribeToTopics")
End Sub

Private Sub RequestNotificationPermission
	Dim p As Phone
	If p.SdkVersion >= 33 Then
		rp.CheckAndRequest("android.permission.POST_NOTIFICATIONS")
	End If
End Sub

Private Sub BuildUI(w As Int, h As Int)
	Root.RemoveAllViews
	LastW = w
	LastH = h

	PnlContent = xui.CreatePanel("")
	PnlContent.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(PnlContent, 0, 0, w, h)

	Dim y As Int = 0

	' هدر بالای صفحه
	Dim pnlHeader As B4XView = xui.CreatePanel("")
	pnlHeader.Color = Theme.COLOR_BG_PRIMARY
	PnlContent.AddView(pnlHeader, 0, y, w, 58dip)
	Dim lblHeader As B4XView = Theme.MakeLabel("درخواست‌های Depix", 16, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlHeader.AddView(lblHeader, 174dip, 8dip, Max(80dip, w - 186dip), 42dip)

	Dim btnLogout As Button
	btnLogout.Initialize("BtnLogout")
	btnLogout.Text = "خروج"
	Theme.StyleButtonEx(btnLogout, Theme.COLOR_BG_TERTIARY, Theme.COLOR_BRAND_600, Theme.RADIUS_SM, 12, Theme.COLOR_BG_TERTIARY, 0)
	pnlHeader.AddView(btnLogout, 12dip, 11dip, 62dip, 36dip)

	Dim btnRefresh As Button
	btnRefresh.Initialize("BtnRefresh")
	btnRefresh.Text = "بروزرسانی"
	Theme.StyleButtonEx(btnRefresh, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_PRIMARY, Theme.RADIUS_SM, 12, Theme.COLOR_BG_TERTIARY, 0)
	pnlHeader.AddView(btnRefresh, 80dip, 11dip, 86dip, 36dip)
	y = y + 58dip

	Dim divider As B4XView = xui.CreatePanel("")
	divider.Color = Theme.COLOR_BORDER_SUBTLE
	PnlContent.AddView(divider, 0, y, w, 1dip)
	y = y + 1dip

	' نوار آمار خلاصه
	PnlSummary = xui.CreatePanel("")
	PnlSummary.Color = Theme.COLOR_BG_SECONDARY
	PnlContent.AddView(PnlSummary, 0, y, w, 76dip)
	RenderSummaryPlaceholder
	y = y + 76dip

	' جستجو
	Dim pnlSearch As B4XView = xui.CreatePanel("")
	pnlSearch.Color = Theme.COLOR_BG_SECONDARY
	PnlContent.AddView(pnlSearch, 0, y, w, 54dip)
	EdtSearch.Initialize("EdtSearch")
	EdtSearch.Hint = "جستجو در نام، تلفن، ایمیل..."
	EdtSearch.SingleLine = True
	Theme.StyleInput(EdtSearch)
	pnlSearch.AddView(EdtSearch, 90dip, 5dip, Max(100dip, w - 102dip), 44dip)

	Dim btnSearch As Button
	btnSearch.Initialize("BtnSearch")
	btnSearch.Text = "جستجو"
	Theme.StyleButtonEx(btnSearch, Theme.COLOR_SURFACE_INVERSE, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD, 13, Theme.COLOR_SURFACE_INVERSE, 0)
	pnlSearch.AddView(btnSearch, 12dip, 5dip, 70dip, 44dip)
	y = y + 54dip

	' چیپ‌های فیلتر وضعیت
	PnlFilters = xui.CreatePanel("")
	PnlFilters.Color = Theme.COLOR_BG_SECONDARY
	PnlContent.AddView(PnlFilters, 0, y, w, 46dip)
	BuildFilterChips
	y = y + 46dip

	' چیپ‌های فیلتر نوع درخواست
	PnlTypeFilters = xui.CreatePanel("")
	PnlTypeFilters.Color = Theme.COLOR_BG_SECONDARY
	PnlContent.AddView(PnlTypeFilters, 0, y, w, 44dip)
	BuildTypeChips
	y = y + 44dip

	SvLeads.Initialize(Max(400dip, h - y))
	SvLeads.Color = Theme.COLOR_BG_SECONDARY
	PnlContent.AddView(SvLeads, 0, y, w, Max(100dip, h - y))
	SvLeads.Panel.Width = w

	LblStatusMsg = Theme.MakeLabel("", 13, Theme.COLOR_TEXT_SECONDARY, False, False)
	LblStatusMsg.Visible = False
	PnlContent.AddView(LblStatusMsg, 16dip, y + 24dip, Max(100dip, w - 32dip), 72dip)
End Sub

Private Sub BuildFilterChips
	PnlFilters.RemoveAllViews
	Dim containerW As Int = PnlFilters.Width
	If containerW <= 0 Then containerW = GetPageWidth
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlFilters.AddView(hsv, 0, 0, containerW, 46dip)

	Dim filters As List
	filters.Initialize
	filters.Add(CreateMap("key": "", "label": "همه"))
	For Each st As String In Models.AllStatuses
		filters.Add(CreateMap("key": st, "label": Models.StatusLabel(st)))
	Next

	Dim widths(filters.Size) As Int
	Dim totalW As Int = 24dip
	For i = 0 To filters.Size - 1
		Dim f As Map = filters.Get(i)
		Dim lbl As String = f.Get("label")
		widths(i) = Max(64dip, Theme.MeasureTextWidth(lbl, 12, True) + 28dip)
		totalW = totalW + widths(i)
		If i > 0 Then totalW = totalW + 8dip
	Next

	Dim x As Int = 12dip
	If totalW < containerW Then
		x = containerW - totalW + 12dip
		hsv.Panel.Width = containerW
	Else
		hsv.Panel.Width = totalW
	End If

	For i = filters.Size - 1 To 0 Step -1
		Dim f As Map = filters.Get(i)
		Dim key As String = f.Get("key")
		Dim lbl As String = f.Get("label")
		Dim btn As Button
		btn.Initialize("BtnFilterChip")
		btn.Tag = key
		btn.Text = lbl
		Dim active As Boolean = (key = CurrentStatus)
		If active Then
			Theme.StyleButtonEx(btn, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL, 12, Theme.COLOR_BRAND_600, 0)
		Else
			Theme.StyleButtonEx(btn, Theme.COLOR_BG_PRIMARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL, 12, Theme.COLOR_BORDER_SUBTLE, 1)
		End If
		hsv.Panel.AddView(btn, x, 6dip, widths(i), 34dip)
		x = x + widths(i) + 8dip
	Next

	If totalW >= containerW Then
		CallSubDelayed2(Me, "ScrollHsvToRight", hsv)
	End If
End Sub

Private Sub BuildTypeChips
	PnlTypeFilters.RemoveAllViews
	Dim containerW As Int = PnlTypeFilters.Width
	If containerW <= 0 Then containerW = GetPageWidth
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlTypeFilters.AddView(hsv, 0, 0, containerW, 44dip)

	Dim filters As List
	filters.Initialize
	filters.Add(CreateMap("key": "", "label": "همه نوع‌ها"))
	For Each lt As String In Models.AllLeadTypes
		filters.Add(CreateMap("key": lt, "label": Models.LeadTypeLabel(lt)))
	Next

	Dim widths(filters.Size) As Int
	Dim totalW As Int = 24dip
	For i = 0 To filters.Size - 1
		Dim f As Map = filters.Get(i)
		Dim lbl As String = f.Get("label")
		widths(i) = Max(64dip, Theme.MeasureTextWidth(lbl, 12, True) + 28dip)
		totalW = totalW + widths(i)
		If i > 0 Then totalW = totalW + 8dip
	Next

	Dim x As Int = 12dip
	If totalW < containerW Then
		x = containerW - totalW + 12dip
		hsv.Panel.Width = containerW
	Else
		hsv.Panel.Width = totalW
	End If

	For i = filters.Size - 1 To 0 Step -1
		Dim f As Map = filters.Get(i)
		Dim key As String = f.Get("key")
		Dim lbl As String = f.Get("label")
		Dim btn As Button
		btn.Initialize("BtnTypeChip")
		btn.Tag = key
		btn.Text = lbl
		Dim active As Boolean = (key = CurrentType)
		If active Then
			Theme.StyleButtonEx(btn, Theme.COLOR_SURFACE_INVERSE, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL, 12, Theme.COLOR_SURFACE_INVERSE, 0)
		Else
			Theme.StyleButtonEx(btn, Theme.COLOR_BG_PRIMARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL, 12, Theme.COLOR_BORDER_SUBTLE, 1)
		End If
		hsv.Panel.AddView(btn, x, 5dip, widths(i), 34dip)
		x = x + widths(i) + 8dip
	Next

	If totalW >= containerW Then
		CallSubDelayed2(Me, "ScrollHsvToRight", hsv)
	End If
End Sub

Private Sub ScrollHsvToRight(hsv As HorizontalScrollView)
	If hsv.IsInitialized Then
		hsv.ScrollPosition = Max(0, hsv.Panel.Width - hsv.Width)
	End If
End Sub

Public Sub LoadInitialData
	If PnlContent.IsInitialized Then PnlContent.Visible = True
	InitPushOnce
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

Private Sub RenderSummaryPlaceholder
	Dim cards As List
	cards.Initialize
	cards.Add(CreateMap("label": "تبدیل", "val": "-", "color": Theme.COLOR_SUCCESS))
	cards.Add(CreateMap("label": "در تماس", "val": "-", "color": Theme.COLOR_WARNING))
	cards.Add(CreateMap("label": "جدید", "val": "-", "color": Theme.COLOR_BRAND_600))
	cards.Add(CreateMap("label": "کل", "val": "-", "color": Theme.COLOR_TEXT_PRIMARY))
	DrawSummaryCards(cards)
End Sub

Private Sub LoadSummary
	Wait For (Starter.GetApi.GetSummary) Complete (res As ApiResult)
	If res.Success = False Or res.Data.IsInitialized = False Then Return
	LastSummary = res.Data
	RenderSummary(res.Data)
End Sub

Private Sub RenderSummary(data As Map)
	Dim byStatus As Map
	If data.ContainsKey("by_status") And data.Get("by_status") <> Null Then
		byStatus = data.Get("by_status")
	Else
		byStatus.Initialize
	End If
	Dim cards As List
	cards.Initialize
	cards.Add(CreateMap("label": "تبدیل", "val": Models.SafeInt(byStatus, "converted", 0), "color": Theme.COLOR_SUCCESS))
	cards.Add(CreateMap("label": "در تماس", "val": Models.SafeInt(byStatus, "contacted", 0), "color": Theme.COLOR_WARNING))
	cards.Add(CreateMap("label": "جدید", "val": Models.SafeInt(byStatus, "new", 0), "color": Theme.COLOR_BRAND_600))
	cards.Add(CreateMap("label": "کل", "val": Models.SafeInt(data, "total", 0), "color": Theme.COLOR_TEXT_PRIMARY))
	DrawSummaryCards(cards)
End Sub

Private Sub DrawSummaryCards(cards As List)
	PnlSummary.RemoveAllViews
	Dim w As Int = PnlSummary.Width
	If w <= 0 Then w = GetPageWidth
	Dim gap As Int = 8dip
	Dim cw As Int = Max(56dip, (w - 24dip - (gap * 3)) / 4)
	Dim x As Int = 12dip

	For Each c As Map In cards
		Dim pnl As B4XView = xui.CreatePanel("")
		PnlSummary.AddView(pnl, x, 7dip, cw, 62dip)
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
		SvLeads.Panel.Height = SvLeads.Height
	End If

	Wait For (Starter.GetApi.GetLeads(CurrentPage, 20, CurrentStatus, CurrentType, CurrentQuery)) Complete (res As ApiResult)
	If res.Success = False Then
		LblStatusMsg.Text = res.ErrorMessage
		LblStatusMsg.Visible = True
		Return
	End If

	TotalPages = Models.SafeInt(res.Data, "total_pages", 1)
	If res.Data.ContainsKey("items") And res.Data.Get("items") <> Null Then
		Dim newItems As List = res.Data.Get("items")
		If newItems.IsInitialized Then
			For Each item As Map In newItems
				ItemsList.Add(item)
			Next
		End If
	End If

	RenderLeadsList
End Sub

Private Sub RenderLeadsList
	SvLeads.Panel.RemoveAllViews
	If ItemsList.Size = 0 Then
		LblStatusMsg.Text = "درخواستی با این فیلتر یافت نشد."
		LblStatusMsg.Visible = True
		SvLeads.Panel.Height = SvLeads.Height
		Return
	End If
	LblStatusMsg.Visible = False

	Dim w As Int = SvLeads.Width
	If w <= 0 Then w = GetPageWidth
	Dim pad As Int = 12dip
	Dim cardW As Int = Max(200dip, w - (pad * 2))
	Dim y As Int = 8dip

	For Each item As Map In ItemsList
		Dim cardH As Int = 122dip
		Dim pnl As B4XView = xui.CreatePanel("LeadCard")
		pnl.Tag = Models.SafeStr(item, "id", "")
		SvLeads.Panel.AddView(pnl, pad, y, cardW, cardH)
		Theme.StyleCard(pnl, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

		Dim st As String = Models.SafeStr(item, "status", "new")
		Dim stLabel As String = Models.StatusLabel(st)
		Dim badgeW As Int = Max(76dip, Theme.MeasureTextWidth(stLabel, 11, True) + 22dip)
		Dim badge As B4XView = Theme.MakeBadge(stLabel, Models.StatusTextColor(st), Models.StatusBgColor(st))
		pnl.AddView(badge, 14dip, 13dip, badgeW, 24dip)

		Dim lblName As B4XView = Theme.MakeLabel(Models.SafeStr(item, "full_name", "بدون نام"), 15, Theme.COLOR_TEXT_PRIMARY, True, True)
		pnl.AddView(lblName, 14dip + badgeW + 8dip, 12dip, Max(60dip, cardW - badgeW - 38dip), 26dip)

		Dim leadTypeStr As String = Models.LeadTypeLabel(Models.SafeStr(item, "lead_type", ""))
		Dim phoneStr As String = Models.SafeStr(item, "phone", "-")
		Dim lblSub As B4XView = Theme.MakeLabel(leadTypeStr & "  •  " & phoneStr, 13, Theme.COLOR_TEXT_SECONDARY, False, True)
		pnl.AddView(lblSub, 16dip, 46dip, cardW - 32dip, 22dip)

		Dim snippet As String = Models.SafeStr(item, "project_type", "")
		If snippet = "" Then snippet = Models.SafeStr(item, "consultation_topic", "")
		If snippet = "" Then snippet = Models.SafeStr(item, "description", "")
		Dim lblDesc As B4XView = Theme.MakeLabel(snippet, 12, Theme.COLOR_TEXT_MUTED, False, True)
		pnl.AddView(lblDesc, 16dip, 72dip, cardW - 32dip, 20dip)

		Dim lblDate As B4XView = Theme.MakeLabel(Models.FormatShortDate(Models.SafeStr(item, "created_at", "")), 11, Theme.COLOR_TEXT_MUTED, False, True)
		pnl.AddView(lblDate, 16dip, 96dip, cardW - 32dip, 18dip)

		y = y + cardH + 10dip
	Next

	If CurrentPage < TotalPages Then
		Dim btnMore As Button
		btnMore.Initialize("BtnLoadMore")
		btnMore.Text = "نمایش بیشتر"
		Theme.StyleButtonEx(btnMore, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BRAND_600, Theme.RADIUS_MD, 13, Theme.COLOR_BRAND_600, 1)
		SvLeads.Panel.AddView(btnMore, pad, y, cardW, 44dip)
		y = y + 54dip
	End If

	SvLeads.Panel.Width = w
	SvLeads.Panel.Height = Max(SvLeads.Height, y + 16dip)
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

Private Sub EdtSearch_EnterPressed
	BtnSearch_Click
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
	Wait For (Starter.GetApi.Logout) Complete (res As ApiResult)
	ItemsList.Clear
	Dim emptyMap As Map
	LastSummary = emptyMap
	If PnlContent.IsInitialized Then PnlContent.Visible = False
	B4XPages.ShowPageAndRemovePreviousPages("LoginPage")
End Sub
