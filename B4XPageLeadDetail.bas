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
	Private CurrentLeadData As Map
	Private LastW As Int
	Private LastH As Int
	Private su As StringUtils
End Sub

Public Sub Initialize As Object
	Return Me
End Sub

Private Sub B4XPage_Created (Root1 As B4XView)
	Root = Root1
	Root.Color = Theme.COLOR_BG_SECONDARY
	B4XPages.SetTitle(Me, "جزئیات درخواست")
	BuildShell(GetPageWidth, GetPageHeight)
End Sub

Private Sub B4XPage_Resize (Width As Int, Height As Int)
	If Width <= 0 Or Height <= 0 Then Return
	If Width = LastW And Height = LastH Then Return
	BuildShell(Width, Height)
	If CurrentLeadData.IsInitialized Then
		RenderDetail(CurrentLeadData)
	End If
End Sub

Private Sub GetPageWidth As Int
	If Root.Width > 0 Then Return Root.Width
	Return 100%x
End Sub

Private Sub GetPageHeight As Int
	If Root.Height > 0 Then Return Root.Height
	Return 100%y
End Sub

Private Sub BuildShell(w As Int, h As Int)
	Root.RemoveAllViews
	LastW = w
	LastH = h

	Dim pnlHeader As B4XView = xui.CreatePanel("")
	pnlHeader.Color = Theme.COLOR_BG_PRIMARY
	Root.AddView(pnlHeader, 0, 0, w, 56dip)

	Dim btnBack As Button
	btnBack.Initialize("BtnBack")
	btnBack.Text = "بازگشت"
	Theme.StyleButtonEx(btnBack, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_PRIMARY, Theme.RADIUS_SM, 12, Theme.COLOR_BG_TERTIARY, 0)
	pnlHeader.AddView(btnBack, 12dip, 10dip, 76dip, 36dip)

	Dim lblTitle As B4XView = Theme.MakeLabel("جزئیات درخواست", 16, Theme.COLOR_TEXT_PRIMARY, True, True)
	pnlHeader.AddView(lblTitle, 96dip, 8dip, Max(80dip, w - 112dip), 40dip)

	Dim divider As B4XView = xui.CreatePanel("")
	divider.Color = Theme.COLOR_BORDER_SUBTLE
	Root.AddView(divider, 0, 56dip, w, 1dip)

	SvDetail.Initialize(Max(400dip, h - 57dip))
	SvDetail.Color = Theme.COLOR_BG_SECONDARY
	Root.AddView(SvDetail, 0, 57dip, w, Max(100dip, h - 57dip))
	SvDetail.Panel.Width = w
End Sub

Public Sub LoadLead(leadId As String)
	CurrentLeadId = leadId
	Dim emptyMap As Map
	CurrentLeadData = emptyMap
	If SvDetail.IsInitialized = False Then BuildShell(GetPageWidth, GetPageHeight)

	SvDetail.Panel.RemoveAllViews
	Dim msgW As Int = Max(100dip, SvDetail.Width - 32dip)
	Dim lblLoading As B4XView = Theme.MakeLabel("در حال بارگذاری...", 14, Theme.COLOR_TEXT_SECONDARY, False, False)
	SvDetail.Panel.AddView(lblLoading, 16dip, 24dip, msgW, 32dip)

	Wait For (Starter.GetApi.GetLeadDetail(leadId)) Complete (res As ApiResult)
	If res.Success = False Or res.Data.IsInitialized = False Then
		SvDetail.Panel.RemoveAllViews
		Dim lblErr As B4XView = Theme.MakeLabel(res.ErrorMessage, 14, Theme.COLOR_ERROR, False, False)
		SvDetail.Panel.AddView(lblErr, 16dip, 24dip, msgW, 64dip)
		Return
	End If

	CurrentLeadData = res.Data
	RenderDetail(res.Data)
End Sub

Private Sub AddMeasuredLabel(parent As B4XView, text As String, size As Float, color As Int, isBold As Boolean, x As Int, y As Int, width As Int, minH As Int) As Int
	Dim xv As B4XView = Theme.MakeLabel(text, size, color, isBold, True)
	parent.AddView(xv, x, y, width, minH)
	Dim l As Label = xv
	Dim h As Int = Max(minH, su.MeasureMultilineTextHeight(l, l.Text) + 6dip)
	xv.Height = h
	Return h
End Sub

Private Sub RenderDetail(d As Map)
	SvDetail.Panel.RemoveAllViews
	Dim w As Int = SvDetail.Width
	If w <= 0 Then w = GetPageWidth
	Dim pad As Int = 12dip
	Dim cardW As Int = Max(200dip, w - (pad * 2))
	Dim innerW As Int = cardW - 32dip
	Dim y As Int = 12dip

	SelectedStatus = Models.SafeStr(d, "status", "new")
	CurrentPhone = Models.SafeStr(d, "phone", "")

	' کارت مشخصات مشتری و تماس
	Dim pnlInfo As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlInfo, pad, y, cardW, 200dip)
	Theme.StyleCard(pnlInfo, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim iy As Int = 14dip
	iy = iy + AddMeasuredLabel(pnlInfo, Models.SafeStr(d, "full_name", "-"), 18, Theme.COLOR_TEXT_PRIMARY, True, 16dip, iy, innerW, 28dip) + 4dip
	iy = iy + AddMeasuredLabel(pnlInfo, Models.LeadTypeLabel(Models.SafeStr(d, "lead_type", "")) & "  •  " & Models.FormatShortDate(Models.SafeStr(d, "created_at", "")), 12, Theme.COLOR_TEXT_MUTED, False, 16dip, iy, innerW, 20dip) + 6dip
	Dim phoneDisplay As String = CurrentPhone
	If phoneDisplay = "" Then phoneDisplay = "-"
	iy = iy + AddMeasuredLabel(pnlInfo, "تلفن: " & phoneDisplay, 14, Theme.COLOR_TEXT_PRIMARY, False, 16dip, iy, innerW, 24dip) + 6dip

	Dim prefChannel As String = Models.SafeStr(d, "preferred_contact_channel", "").ToLowerCase
	If CurrentPhone <> "" Then
		Dim btnW As Int = Max(64dip, (cardW - 48dip) / 3)
		Dim callPref As Boolean = (prefChannel = "phone" Or prefChannel = "call")
		Dim waPref As Boolean = (prefChannel = "whatsapp")
		Dim tgPref As Boolean = (prefChannel = "telegram")

		Dim btnCall As Button
		btnCall.Initialize("BtnCall")
		btnCall.Text = "تماس"
		Theme.StyleButtonEx(btnCall, IIf(callPref, Theme.COLOR_BRAND_600, Theme.COLOR_SUCCESS_BG), IIf(callPref, Theme.COLOR_TEXT_INVERSE, Theme.COLOR_SUCCESS), Theme.RADIUS_SM, 13, IIf(callPref, Theme.COLOR_BRAND_600, Theme.COLOR_SUCCESS_BG), 0)
		pnlInfo.AddView(btnCall, 16dip + (btnW + 8dip) * 2, iy, btnW, 36dip)

		Dim btnWa As Button
		btnWa.Initialize("BtnWhatsApp")
		btnWa.Text = "واتساپ"
		Theme.StyleButtonEx(btnWa, IIf(waPref, Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), IIf(waPref, Theme.COLOR_TEXT_INVERSE, Theme.COLOR_TEXT_PRIMARY), Theme.RADIUS_SM, 13, IIf(waPref, Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), 0)
		pnlInfo.AddView(btnWa, 16dip + btnW + 8dip, iy, btnW, 36dip)

		Dim btnTg As Button
		btnTg.Initialize("BtnTelegram")
		btnTg.Text = "تلگرام"
		Theme.StyleButtonEx(btnTg, IIf(tgPref, Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), IIf(tgPref, Theme.COLOR_TEXT_INVERSE, Theme.COLOR_TEXT_PRIMARY), Theme.RADIUS_SM, 13, IIf(tgPref, Theme.COLOR_BRAND_600, Theme.COLOR_BG_TERTIARY), 0)
		pnlInfo.AddView(btnTg, 16dip, iy, btnW, 36dip)
		iy = iy + 44dip
	End If

	iy = iy + AddMeasuredLabel(pnlInfo, "ایمیل: " & Models.SafeStr(d, "email", "-"), 13, Theme.COLOR_TEXT_SECONDARY, False, 16dip, iy, innerW, 22dip) + 4dip
	iy = iy + AddMeasuredLabel(pnlInfo, "کانال ترجیحی: " & Models.SafeStr(d, "preferred_contact_channel", "-"), 13, Theme.COLOR_TEXT_SECONDARY, False, 16dip, iy, innerW, 22dip)
	pnlInfo.Height = iy + 14dip
	y = y + pnlInfo.Height + 12dip

	' کارت جزئیات فنی / توضیحات
	Dim pnlBody As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlBody, pad, y, cardW, 200dip)
	Theme.StyleCard(pnlBody, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim by As Int = 14dip
	Dim projType As String = Models.SafeStr(d, "project_type", "-")
	Dim timeline As String = Models.SafeStr(d, "timeline", "-")
	Dim topic As String = Models.SafeStr(d, "consultation_topic", "-")
	by = by + AddMeasuredLabel(pnlBody, "نوع پروژه: " & projType & "  |  زمان‌بندی: " & timeline, 13, Theme.COLOR_TEXT_PRIMARY, False, 16dip, by, innerW, 24dip) + 6dip
	by = by + AddMeasuredLabel(pnlBody, "موضوع مشاوره: " & topic, 13, Theme.COLOR_TEXT_SECONDARY, False, 16dip, by, innerW, 24dip) + 6dip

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
	by = by + AddMeasuredLabel(pnlBody, "امکانات درخواستی: " & featText, 13, Theme.COLOR_TEXT_SECONDARY, False, 16dip, by, innerW, 24dip) + 6dip

	Dim desc As String = Models.SafeStr(d, "description", "-")
	by = by + AddMeasuredLabel(pnlBody, "توضیحات: " & desc, 13, Theme.COLOR_TEXT_PRIMARY, False, 16dip, by, innerW, 28dip) + 6dip

	Dim srcName As String = "-"
	If d.ContainsKey("source_service") And d.Get("source_service") <> Null Then
		Dim sm As Map = d.Get("source_service")
		If sm.IsInitialized Then srcName = Models.SafeStr(sm, "name", "-")
	End If
	Dim srcPath As String = Models.SafeStr(d, "source_path", "-")
	by = by + AddMeasuredLabel(pnlBody, "مبدأ: " & srcName & " (" & srcPath & ")", 12, Theme.COLOR_TEXT_MUTED, False, 16dip, by, innerW, 22dip)
	pnlBody.Height = by + 14dip
	y = y + pnlBody.Height + 12dip

	' کارت مدیریت وضعیت و یادداشت ادمین
	Dim pnlEdit As B4XView = xui.CreatePanel("")
	SvDetail.Panel.AddView(pnlEdit, pad, y, cardW, 280dip)
	Theme.StyleCard(pnlEdit, Theme.COLOR_BG_PRIMARY, Theme.COLOR_BORDER_SUBTLE, Theme.RADIUS_CARD)

	Dim ey As Int = 14dip
	pnlEdit.AddView(Theme.MakeLabel("تغییر وضعیت و یادداشت ادمین", 15, Theme.COLOR_TEXT_PRIMARY, True, True), 16dip, ey, innerW, 26dip)
	ey = ey + 32dip

	PnlStatusChips = xui.CreatePanel("")
	pnlEdit.AddView(PnlStatusChips, 12dip, ey, cardW - 24dip, 44dip)
	BuildStatusChips
	ey = ey + 52dip

	EdtNotes.Initialize("")
	EdtNotes.Hint = "یادداشت ادمین..."
	EdtNotes.SingleLine = False
	EdtNotes.Text = Models.SafeStr(d, "admin_notes", "")
	Theme.StyleInput(EdtNotes)
	EdtNotes.Gravity = Bit.Or(Gravity.RIGHT, Gravity.TOP)
	EdtNotes.Padding = Array As Int(12dip, 10dip, 12dip, 10dip)
	pnlEdit.AddView(EdtNotes, 16dip, ey, innerW, 96dip)
	ey = ey + 104dip

	LblFeedback = Theme.MakeLabel("", 12, Theme.COLOR_SUCCESS, False, True)
	LblFeedback.Visible = False
	pnlEdit.AddView(LblFeedback, 16dip, ey, innerW, 24dip)
	ey = ey + 30dip

	BtnSave.Initialize("BtnSave")
	BtnSave.Text = "ذخیره تغییرات"
	Theme.StyleButtonEx(BtnSave, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_MD, 14, Theme.COLOR_BRAND_600, 0)
	pnlEdit.AddView(BtnSave, 16dip, ey, innerW, 46dip)
	ey = ey + 46dip

	pnlEdit.Height = ey + 16dip
	y = y + pnlEdit.Height

	SvDetail.Panel.Width = w
	SvDetail.Panel.Height = Max(SvDetail.Height, y + 24dip)
End Sub

Private Sub BuildStatusChips
	PnlStatusChips.RemoveAllViews
	Dim containerW As Int = PnlStatusChips.Width
	If containerW <= 0 Then containerW = Max(200dip, GetPageWidth - 48dip)
	Dim hsv As HorizontalScrollView
	hsv.Initialize(0, "")
	PnlStatusChips.AddView(hsv, 0, 0, containerW, 44dip)

	Dim statuses As List = Models.AllStatuses
	Dim widths(statuses.Size) As Int
	Dim totalW As Int = 8dip
	For i = 0 To statuses.Size - 1
		Dim st As String = statuses.Get(i)
		Dim lbl As String = Models.StatusLabel(st)
		widths(i) = Max(68dip, Theme.MeasureTextWidth(lbl, 12, True) + 26dip)
		totalW = totalW + widths(i)
		If i > 0 Then totalW = totalW + 8dip
	Next

	Dim x As Int = 4dip
	If totalW < containerW Then
		x = containerW - totalW + 4dip
		hsv.Panel.Width = containerW
	Else
		hsv.Panel.Width = totalW
	End If

	For i = statuses.Size - 1 To 0 Step -1
		Dim st As String = statuses.Get(i)
		Dim lbl As String = Models.StatusLabel(st)
		Dim btn As Button
		btn.Initialize("BtnStatusChip")
		btn.Tag = st
		btn.Text = lbl
		If st = SelectedStatus Then
			Theme.StyleButtonEx(btn, Theme.COLOR_BRAND_600, Theme.COLOR_TEXT_INVERSE, Theme.RADIUS_FULL, 12, Theme.COLOR_BRAND_600, 0)
		Else
			Theme.StyleButtonEx(btn, Theme.COLOR_BG_TERTIARY, Theme.COLOR_TEXT_SECONDARY, Theme.RADIUS_FULL, 12, Theme.COLOR_BG_TERTIARY, 0)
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

Private Sub BtnStatusChip_Click
	Dim btn As Button = Sender
	SelectedStatus = btn.Tag
	BuildStatusChips
End Sub

Private Sub BtnSave_Click
	BtnSave.Enabled = False
	BtnSave.Text = "در حال ذخیره..."
	LblFeedback.Visible = False

	Wait For (Starter.GetApi.PatchLead(CurrentLeadId, SelectedStatus, EdtNotes.Text.Trim)) Complete (res As ApiResult)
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

Private Sub ShowActionError(msg As String)
	Log(msg)
	If LblFeedback.IsInitialized Then
		LblFeedback.TextColor = Theme.COLOR_ERROR
		LblFeedback.Text = msg
		LblFeedback.Visible = True
	End If
End Sub

Private Sub BtnCall_Click
	If CurrentPhone = "" Then Return
	Try
		Dim in As Intent
		in.Initialize(in.ACTION_VIEW, "tel:" & CurrentPhone)
		StartActivity(in)
	Catch
		ShowActionError("برنامه‌ای برای برقراری تماس پیدا نشد.")
	End Try
End Sub

Private Sub BtnWhatsApp_Click
	Dim p As String = NormalizeIntlPhone(CurrentPhone)
	If p = "" Then Return
	Try
		Dim in As Intent
		in.Initialize(in.ACTION_VIEW, "https://wa.me/" & p)
		StartActivity(in)
	Catch
		ShowActionError("امکان باز کردن واتساپ وجود ندارد.")
	End Try
End Sub

Private Sub BtnTelegram_Click
	Dim p As String = NormalizeIntlPhone(CurrentPhone)
	If p = "" Then Return
	Try
		Dim in As Intent
		in.Initialize(in.ACTION_VIEW, "https://t.me/+" & p)
		StartActivity(in)
	Catch
		ShowActionError("امکان باز کردن تلگرام وجود ندارد.")
	End Try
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
