B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=StaticCode
Version=12.8
@EndOfDesignText@
' توابع کمکی پارس امن JSON و نگاشت وضعیت‌ها و نوع درخواست‌ها
Sub Process_Globals

End Sub

Public Sub SafeStr(m As Map, key As String, defaultVal As String) As String
	If m.IsInitialized = False Then Return defaultVal
	If m.ContainsKey(key) = False Then Return defaultVal
	Dim v As Object = m.Get(key)
	If v = Null Then Return defaultVal
	Dim s As String = v
	If s = "null" Then Return defaultVal
	Return s
End Sub

Public Sub SafeInt(m As Map, key As String, defaultVal As Int) As Int
	If m.IsInitialized = False Then Return defaultVal
	If m.ContainsKey(key) = False Then Return defaultVal
	Dim v As Object = m.Get(key)
	If v = Null Then Return defaultVal
	If IsNumber(v) Then Return v
	Return defaultVal
End Sub

Public Sub StatusLabel(status As String) As String
	Select status
		Case "new": Return "جدید"
		Case "contacted": Return "تماس گرفته شد"
		Case "qualified": Return "واجد شرایط"
		Case "converted": Return "تبدیل شده"
		Case "archived": Return "بایگانی"
		Case Else: Return status
	End Select
End Sub

Public Sub StatusTextColor(status As String) As Int
	Select status
		Case "new": Return Theme.COLOR_BRAND_600
		Case "contacted": Return Theme.COLOR_WARNING
		Case "qualified": Return Theme.COLOR_TEXT_PRIMARY
		Case "converted": Return Theme.COLOR_SUCCESS
		Case "archived": Return Theme.COLOR_TEXT_SECONDARY
		Case Else: Return Theme.COLOR_TEXT_SECONDARY
	End Select
End Sub

Public Sub StatusBgColor(status As String) As Int
	Select status
		Case "new": Return Theme.COLOR_BRAND_50
		Case "contacted": Return Theme.COLOR_WARNING_BG
		Case "qualified": Return Theme.COLOR_BG_TERTIARY
		Case "converted": Return Theme.COLOR_SUCCESS_BG
		Case "archived": Return Theme.COLOR_BG_TERTIARY
		Case Else: Return Theme.COLOR_BG_TERTIARY
	End Select
End Sub

Public Sub LeadTypeLabel(leadType As String) As String
	Select leadType
		Case "project_order": Return "سفارش پروژه"
		Case "consultation": Return "درخواست مشاوره"
		Case "contact": Return "پیام تماس"
		Case Else: Return leadType
	End Select
End Sub

Public Sub AllStatuses As List
	Dim l As List
	l.Initialize2(Array As String("new", "contacted", "qualified", "converted", "archived"))
	Return l
End Sub

Public Sub AllLeadTypes As List
	Dim l As List
	l.Initialize2(Array As String("project_order", "consultation", "contact"))
	Return l
End Sub

Public Sub FormatShortDate(isoDate As String) As String
	If isoDate.Length >= 16 Then
		Return isoDate.SubString2(0, 10) & " " & isoDate.SubString2(11, 16)
	End If
	Return isoDate
End Sub
