B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
Sub Class_Globals
	Private Root As B4XView
	Private xui As XUI
	Private SvDetail As ScrollView
	Private CurrentLeadId As String
	Private SelectedStatus As String
	Private EdtNotes As EditText
	Private BtnSave As Button
	Private PnlStatusChips As B4XView
	Private LblFeedback As B4XView
	Private CurrentPhone As String
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Theme.COLOR_BG_SECONDARY
	B4XPages.SetTitle(Me, "جزئیات درخواست")

	Dim w As Int = Root.Width
	Dim pnlHeader As B4XView = xui.CreatePanel("")
	pnlHeader.Color = Theme.COLOR_BG_PRIMARY
	Root.AddView(pnlHeader, 0, 0, w, 56dip)

	Dim btnBack As Button
	btnBack.Initialize("BtnBack")
	btnBack.Text = "بازگشت"
	Theme.StyleButton(btnBack, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_PRIMARY, Theme.RADIUS_SM)
	pnlHeader.AddView(btnBack, 12dip, 11dip, 76dip, 34dip)

	Dim lblTitle As B4XView = Theme.MakeLabel("جزئیات درخواست", 17, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlHeader.AddView(lblTitle, 96dip, 8dip, w - 112dip, 40dip)

	SvDetail.Initialize(600dip)
	SvDetail.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(SvDetail, 0, 56dip, w, Root.Height - 56dip)
End Sub

Public Sub LoadLead(leadId As String)
	CurrentLeadId = leadId
	SvDetail.Panel.RemoveAllViews
	Dim lblLoading As B4XView = Theme.MakeLabel("در حال بارگذاری...", 14, Theme.COLOR_TEXT_SECONDARY, False, False)
	SvDetail.Panel.AddView(lblLoading, 16dip, 24dip, SvDetail.Width - 32dip, 32dip)

	Wait For (ApiClient.GetLeadDetail(leadId)) Complete (res As ApiResult)
	If res.Success = False Or res.Data.IsInitialized = False Then
		SvDetail.Panel.RemoveAllViews
		Dim lblErr As B4XView = Theme.MakeLabel(res.ErrorMessage, 14, Theme.COLOR_ERROR, False, False)
		SvDetail.Panel.AddView(lblErr, 16dip, 24dip, SvDetail.Width - 32dip, 48dip)
		Return
	End If

	RenderDetail(res.Data)
End Sub

Private Sub RenderDetail(d As Map)
	SvDetail.Panel.RemoveAllViews
	Dim w As Int = SvDetail.Width
	Dim pad As Int = 12dip
	Dim cardW As Int = w - (pad * 2)
	Dim y As Int = 12dip

	SelectedStatus = Models.SafeStr(d, "status", "new")
	CurrentPhone = Models.SafeStr(d, "phone", "")

	' کارت مشخصات مشتری و تماس
	Dim pnlInfo As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlInfo, pad, y, cardW, 212dip)
	Theme.StyleCard(pnlInfo, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim iy As Int = 14dip
	pnlInfo.AddView(Theme.MakeLabel(Models.SafeStr(d, "full_name", "-"), 18, Theme.COLOR_TEXT_PRIMARY, True, True), 16dip, iy, cardW - 32dip, 28dip)
	iy = iy + 30dip
	pnlInfo.AddView(Theme.MakeLabel(Models.LeadTypeLabel(Models.SafeStr(d, "lead_type", "")) & "  •  " & Models.FormatShortDate(Models.SafeStr(d, "created_at", "")), 12, Theme.COLOR_TEXT_MUTED, False, True), 16dip, iy, cardW - 32dip, 20dip)
	iy = iy + 26dip
	pnlInfo.AddView(Theme.MakeLabel("تلفن: " & CurrentPhone, 14, Theme.COLOR_TEXT_PRIMARY, False, True), 16dip, iy, cardW - 32dip, 24dip)
	iy = iy + 28dip

	Dim prefChannel As String = Models.SafeStr(d, "preferred_contact_channel", "").ToLowerCase
	If CurrentPhone <> "" Then
		Dim btnW As Int = (cardW - 48dip) / 3
		Dim btnCall As Button
		btnCall.Initialize("BtnCall")
		btnCall.Text = "تماس"
		Theme.StyleButton(btnCall, IIf(prefChannel = "phone" Or prefChannel = "call", Theme.COLOR_BRAND_600, Theme.COLOR_SUCCESS_BG), IIf(prefChannel = "phone" Or prefChannel = "call", Theme.COLOR_TEXT_INVERSE, Theme.COLOR_SUCCESS), Theme.RADIUS_SM)
		pnlInfo.AddView(btnCall, 16dip + (btnW + 8dip) * 2, iy, btnW, 32dip)

		Dim btnWa As Button
		btnWa.Initialize("BtnWhatsApp")
		btnWa.Text = "واتساپ"
		Theme.StyleButton(btnWa, IIf(prefChannel = "whatsapp", Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), IIf(prefChannel = "whatsapp", Theme.COLOR_TEXT_INVERSE, Theme.COLOR_TEXT_PRIMARY), Theme.RADIUS_SM)
		pnlInfo.AddView(btnWa, 16dip + btnW + 8dip, iy, btnW, 32dip)

		Dim btnTg As Button
		btnTg.Initialize("BtnTelegram")
		btnTg.Text = "تلگرام"
		Theme.StyleButton(btnTg, IIf(prefChannel = "telegram", Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), IIf(prefChannel = "telegram", Theme.COLOR_TEXT_INVERSE, Theme.COLOR_TEXT_PRIMARY), Theme.RADIUS_SM)
		pnlInfo.AddView(btnTg, 16dip, iy, btnW, 32dip)
	End If
	iy = iy + 40dip
	pnlInfo.AddView(Theme.MakeLabel("ایمیل: " & Models.SafeStr(d, "email", "-"), 13, Theme.COLOR_TEXT_SECONDARY, False, True), 16dip, iy, cardW - 32dip, 22dip)
	iy = iy + 24dip
	pnlInfo.AddView(Theme.MakeLabel("کانال ترجیحی: " & Models.SafeStr(d, "preferred_contact_channel", "-"), 13, Theme.COLOR_TEXT_SECONDARY, False, True), 16dip, iy, cardW - 32dip, 22dip)
	y = y + 224dip

	' کارت جزئیات فنی / توضیحات
	Dim pnlBody As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlBody, pad, y, cardW, 244dip)
	Theme.StyleCard(pnlBody, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim by As Int = 14dip
	Dim projType As String = Models.SafeStr(d, "project_type", "-")
	Dim timeline As String = Models.SafeStr(d, "timeline", "-")
	Dim topic As String = Models.SafeStr(d, "consultation_topic", "-")
	pnlBody.AddView(Theme.MakeLabel("نوع پروژه: " & projType & "  |  زمان‌بندی: " & timeline, 13, Theme.COLOR_TEXT_PRIMARY, False, True), 16dip, by, cardW - 32dip, 24dip)
	by = by + 26dip
	pnlBody.AddView(Theme.MakeLabel("موضوع مشاوره: " & topic, 13, Theme.COLOR_TEXT_SECONDARY, False, True), 16dip, by, cardW - 32dip, 24dip)
	by = by + 26dip

	Dim featText As String = "-"
	If d.ContainsKey("requested_features") And d.Get("requested_features") <> Null Then
		Dim feats As List = d.Get("requested_features")
		If feats.IsInitialized And feats.Size > 0 Then
			Dim sb As StringBuilder
			sb.Initialize
			For i = 0 To feats.Size - 1
				If i > 0 Then sb.Append("، ")
				sb.Append(feats.Get(i))
			Next
			featText = sb.ToString
		End If
	End If
	pnlBody.AddView(Theme.MakeLabel("امکانات درخواستی: " & featText, 13, Theme.COLOR_TEXT_SECONDARY, False, True), 16dip, by, cardW - 32dip, 40dip)
	by = by + 44dip

	Dim desc As String = Models.SafeStr(d, "description", "-")
	Dim lblDesc As B4XView = Theme.MakeLabel("توضیحات: " & desc, 13, Theme.COLOR_TEXT_PRIMARY, False, True)
	pnlBody.AddView(lblDesc, 16dip, by, cardW - 32dip, 72dip)
	by = by + 76dip

	Dim srcName As String = "-"
	If d.ContainsKey("source_service") And d.Get("source_service") <> Null Then
		Dim sm As Map = d.Get("source_service")
		If sm.IsInitialized Then srcName = Models.SafeStr(sm, "name", "-")
	End If
	Dim srcPath As String = Models.SafeStr(d, "source_path", "-")
	pnlBody.AddView(Theme.MakeLabel("مبدأ: " & srcName & " (" & srcPath & ")", 12, Theme.COLOR_TEXT_MUTED, False, True), 16dip, by, cardW - 32dip, 22dip)
	y = y + 256dip

	' کارت مدیریت وضعیت و یادداشت ادمین
	Dim pnlEdit As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlEdit, pad, y, cardW, 270dip)
	Theme.StyleCard(pnlEdit, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	pnlEdit.AddView(Theme.MakeLabel("تغییر وضعیت و یادداشت ادمین", 15, Theme.COLOR_TEXT_PRIMARY, True, True), 16dip, 14dip, cardW - 32dip, 26dip)

	PnlStatusChips = xui.CreatePanel("")
	pnlEdit.AddView(PnlStatusChips, 12dip, 46dip, cardW - 24dip, 44dip)
	BuildStatusChips

	EdtNotes.Initialize("")
	EdtNotes.Hint = "یادداشت ادمین..."
	EdtNotes.SingleLine = False
	EdtNotes.Text = Models.SafeStr(d, "admin_notes", "")
	Theme.StyleInput(EdtNotes)
	EdtNotes.Gravity = Bit.Or(Gravity.RIGHT, Gravity.TOP)
	pnlEdit.AddView(EdtNotes, 16dip, 98dip, cardW - 32dip, 92dip)

	LblFeedback = Theme.MakeLabel("", 12, Theme.COLOR_SUCCESS, False, True)
	LblFeedback.Visible = False
	pnlEdit.AddView(LblFeedback, 16dip, 194dip, cardW - 32dip, 22dip)

	BtnSave.Initialize("BtnSave")
	BtnSave.Text = "ذخیره تغییرات"
	Theme.StyleButton(BtnSave, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD)
	pnlEdit.AddView(BtnSave, 16dip, 218dip, cardW - 32dip, 42dip)

	SvDetail.Panel.Height = y + 290dip
End Sub

Private Sub BuildStatusChips
	PnlStatusChips.RemoveAllViews
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlStatusChips.AddView(hsv, 0, 0, PnlStatusChips.Width, 44dip)

	Dim x As Int = 4dip
	For Each st As String In Models.AllStatuses
		Dim lbl As String = Models.StatusLabel(st)
		Dim btn As Button
		btn.Initialize("BtnStatusChip")
		btn.Tag = st
		btn.Text = lbl
		If st = SelectedStatus Then
			Theme.StyleButton(btn, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL)
		Else
			Theme.StyleButton(btn, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL)
		End If
		Dim bw As Int = Max(72dip, lbl.Length * 10dip + 22dip)
		hsv.Panel.AddView(btn, x, 5dip, bw, 34dip)
		x = x + bw + 8dip
	Next
	hsv.Panel.Width = x + 4dip
End Sub

Private Sub BtnStatusChip_Click
	Dim btn As Button = Sender
	SelectedStatus = btn.Tag
	BuildStatusChips
End Sub

Private Sub BtnSave_Click
	BtnSave.Enabled = False
	BtnSave.Text = "در حال ذخیره..."
	LblFeedback.Visible = False

	Wait For (ApiClient.PatchLead(CurrentLeadId, SelectedStatus, EdtNotes.Text.Trim)) Complete (res As ApiResult)
	BtnSave.Enabled = True
	BtnSave.Text = "ذخیره تغییرات"

	If res.Success Then
		LblFeedback.TextColor = Theme.COLOR_SUCCESS
		LblFeedback.Text = "تغییرات با موفقیت ذخیره شد."
		LblFeedback.Visible = True
		B4XPages.MainPage.RefreshFromPush
	Else
		LblFeedback.TextColor = Theme.COLOR_ERROR
		LblFeedback.Text = res.ErrorMessage
		LblFeedback.Visible = True
	End If
End Sub

Private Sub BtnCall_Click
	If CurrentPhone = "" Then Return
	Dim in As Intent
	in.Initialize(in.ACTION_VIEW, "tel:" & CurrentPhone)
	StartActivity(in)
End Sub

Private Sub BtnWhatsApp_Click
	Dim p As String = NormalizeIntlPhone(CurrentPhone)
	If p = "" Then Return
	Dim in As Intent
	in.Initialize(in.ACTION_VIEW, "https://wa.me/" & p)
	StartActivity(in)
End Sub

Private Sub BtnTelegram_Click
	Dim p As String = NormalizeIntlPhone(CurrentPhone)
	If p = "" Then Return
	Dim in As Intent
	in.Initialize(in.ACTION_VIEW, "https://t.me/+" & p)
	StartActivity(in)
End Sub

Private Sub NormalizeIntlPhone(phone As String) As String
	Dim s As String = phone.Trim.Replace(" ", "").Replace("-", "").Replace("+", "")
	If s.StartsWith("0") And s.Length > 1 Then
		s = "98" & s.SubString(1)
	End If
	Return s
End Sub

Private Sub BtnBack_Click
	B4XPages.ClosePage(Me)
End Sub
