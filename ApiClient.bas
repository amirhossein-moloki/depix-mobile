B4A=true
Group=Default Group
ModulesStructureVersion=1
Type=Class
Version=12.8
@EndOfDesignText@
' کلاینت متمرکز HTTP با مدیریت خطا و رفرش خودکار توکن روی 401
Sub Class_Globals
	' آدرس پایه سرور بک‌اند را پیش از بیلد نهایی تنظیم کنید
	Public BASE_URL As String = "https://api.depix.ir"
	Private IsRefreshing As Boolean = False
End Sub

Public Sub Initialize

End Sub

Public Sub Login(username As String, password As String) As ResumableSub
	Dim body As Map = CreateMap("username": username, "password": password)
	Wait For (Request("POST", "/api/v1/auth/login", body, False, False)) Complete (res As ApiResult)
	If res.Success And res.Data.IsInitialized Then
		Dim isAdmin As Boolean = False
		If res.Data.ContainsKey("user") And res.Data.Get("user") <> Null Then
			Dim userMap As Map = res.Data.Get("user")
			If userMap.IsInitialized And Models.SafeStr(userMap, "role", "") = "admin" Then
				isAdmin = True
			End If
		End If
		If isAdmin = False Then
			res.Success = False
			res.ErrorMessage = "این اپلیکیشن فقط برای حساب‌های ادمین فعال است."
			Return res
		End If
		AuthStore.SaveAuthResponse(res.Data)
	End If
	Return res
End Sub

Public Sub RegisterFcmToken(token As String) As ResumableSub
	If token = "" Or AuthStore.IsLoggedIn = False Then
		Dim emptyRes As ApiResult
		emptyRes.Initialize
		Return emptyRes
	End If
	Dim body As Map = CreateMap("token": token, "platform": "android")
	Wait For (Request("POST", "/api/v1/auth/fcm-token", body, True, True)) Complete (res As ApiResult)
	Return res
End Sub

Public Sub Logout As ResumableSub
	Dim fcm As String = AuthStore.GetFcmToken
	If fcm <> "" And AuthStore.GetAccessToken <> "" Then
		Dim fcmBody As Map = CreateMap("token": fcm)
		Wait For (Request("DELETE", "/api/v1/auth/fcm-token", fcmBody, True, False)) Complete (delRes As ApiResult)
	End If
	Dim rt As String = AuthStore.GetRefreshToken
	If rt <> "" Then
		Dim outBody As Map = CreateMap("refresh_token": rt)
		Wait For (Request("POST", "/api/v1/auth/logout", outBody, False, False)) Complete (outRes As ApiResult)
	End If
	AuthStore.ClearSession
	Dim res As ApiResult
	res.Initialize
	res.Success = True
	Return res
End Sub

Public Sub GetSummary As ResumableSub
	Wait For (Request("GET", "/api/v1/admin/leads/summary", Null, True, True)) Complete (res As ApiResult)
	Return res
End Sub

Public Sub GetLeads(page As Int, perPage As Int, status As String, leadType As String, q As String) As ResumableSub
	Dim sb As StringBuilder
	sb.Initialize
	sb.Append("/api/v1/admin/leads?page=").Append(page).Append("&per_page=").Append(perPage)
	If status <> "" Then sb.Append("&status=").Append(EncodeUrl(status))
	If leadType <> "" Then sb.Append("&lead_type=").Append(EncodeUrl(leadType))
	If q <> "" Then sb.Append("&q=").Append(EncodeUrl(q))
	Wait For (Request("GET", sb.ToString, Null, True, True)) Complete (res As ApiResult)
	Return res
End Sub

Public Sub GetLeadDetail(leadId As String) As ResumableSub
	Wait For (Request("GET", "/api/v1/admin/leads/" & leadId, Null, True, True)) Complete (res As ApiResult)
	Return res
End Sub

Public Sub PatchLead(leadId As String, status As String, adminNotes As String) As ResumableSub
	Dim body As Map
	body.Initialize
	If status <> "" Then body.Put("status", status)
	body.Put("admin_notes", adminNotes)
	Wait For (Request("PATCH", "/api/v1/admin/leads/" & leadId, body, True, True)) Complete (res As ApiResult)
	Return res
End Sub

Private Sub Request(method As String, path As String, bodyMap As Map, requireAuth As Boolean, allowRefresh As Boolean) As ResumableSub
	Dim j As HttpJob
	j.Initialize("", Me)
	Dim url As String = BASE_URL & path
	Dim jsonStr As String = ""
	If bodyMap.IsInitialized Then
		Dim jg As JSONGenerator
		jg.Initialize(bodyMap)
		jsonStr = jg.ToString
	End If

	Select method
		Case "GET"
			j.Download(url)
		Case "POST"
			j.PostString(url, jsonStr)
			j.GetRequest.SetContentType("application/json; charset=utf-8")
		Case "PATCH"
			j.PatchString(url, jsonStr)
			j.GetRequest.SetContentType("application/json; charset=utf-8")
		Case "DELETE"
			j.Delete(url)
			If jsonStr <> "" Then
				j.GetRequest.InitializeDelete2(url, jsonStr.GetBytes("UTF8"))
				j.GetRequest.SetContentType("application/json; charset=utf-8")
			End If
	End Select

	If requireAuth Then
		Dim token As String = AuthStore.GetAccessToken
		If token <> "" Then
			j.GetRequest.SetHeader("Authorization", "Bearer " & token)
		End If
	End If
	j.GetRequest.Timeout = 15000

	Wait For (j) JobDone(j As HttpJob)
	Dim statusCode As Int = 0
	Try
		If j.Response <> Null And j.Response.IsInitialized Then
			statusCode = j.Response.StatusCode
		End If
	Catch
		statusCode = 0
	End Try
	Dim res As ApiResult
	res.Initialize
	res.StatusCode = statusCode

	If j.Success Then
		res.Success = True
		If statusCode <> 204 Then
			res.Body = j.GetString
			TryParseJson(res)
		End If
		j.Release
		Return res
	End If

	Dim errBody As String = ""
	Try
		errBody = j.ErrorMessage
	Catch
		errBody = ""
	End Try
	j.Release

	' تمدید خودکار توکن در صورت دریافت 401
	If statusCode = 401 And requireAuth And allowRefresh Then
		Wait For (RefreshTokens) Complete (refreshed As Boolean)
		If refreshed Then
			Wait For (Request(method, path, bodyMap, True, False)) Complete (retryRes As ApiResult)
			Return retryRes
		Else
			AuthStore.ClearSession
			If B4XPages.IsInitialized Then
				CallSubDelayed(B4XPages.MainPage, "HandleSessionExpired")
			End If
			res.Success = False
			res.ErrorMessage = "نشست شما منقضی شده است. لطفاً دوباره وارد شوید."
			Return res
		End If
	End If

	res.Success = False
	res.Body = errBody
	res.ErrorMessage = ParseErrorMessage(statusCode, errBody)
	Return res
End Sub

Private Sub RefreshTokens As ResumableSub
	Dim rtBefore As String = AuthStore.GetRefreshToken
	If IsRefreshing Then
		Do While IsRefreshing
			Sleep(100)
		Loop
		' اگر درخواست هم‌زمان دیگری توکن را تمدید کرده باشد، نیاز به درخواست مجدد نیست
		If AuthStore.GetRefreshToken <> "" And AuthStore.GetRefreshToken <> rtBefore Then
			Return True
		End If
	End If

	Dim rt As String = AuthStore.GetRefreshToken
	If rt = "" Then Return False

	IsRefreshing = True
	Dim body As Map = CreateMap("refresh_token": rt)
	Wait For (Request("POST", "/api/v1/auth/refresh", body, False, False)) Complete (res As ApiResult)
	IsRefreshing = False

	If res.Success And res.Data.IsInitialized Then
		AuthStore.SaveAuthResponse(res.Data)
		Return True
	End If
	Return False
End Sub

Private Sub TryParseJson(res As ApiResult)
	If res.Body.Trim = "" Then Return
	If res.Body.Trim.StartsWith("{") Then
		Try
			Dim jp As JSONParser
			jp.Initialize(res.Body)
			res.Data = jp.NextObject
		Catch
			Log("JSON parse error: " & LastException.Message)
		End Try
	End If
End Sub

Private Sub ParseErrorMessage(statusCode As Int, errBody As String) As String
	If errBody.Trim.StartsWith("{") Then
		Try
			Dim jp As JSONParser
			jp.Initialize(errBody)
			Dim m As Map = jp.NextObject
			Dim detail As String = Models.SafeStr(m, "detail", "")
			If detail <> "" Then Return detail
			Dim msg As String = Models.SafeStr(m, "message", "")
			If msg <> "" Then Return msg
		Catch
			Log("Error parse skip")
		End Try
	End If
	Select statusCode
		Case 0: Return "خطا در برقراری ارتباط با سرور. اتصال اینترنت را بررسی کنید."
		Case 401: Return "نام کاربری یا رمز عبور اشتباه است."
		Case 403: Return "شما دسترسی لازم برای این عملیات را ندارید."
		Case 404: Return "مورد درخواستی یافت نشد."
		Case Else: Return "خطای سرور (کد " & statusCode & ")"
	End Select
End Sub

Private Sub EncodeUrl(s As String) As String
	Dim su As StringUtils
	Return su.EncodeUrl(s, "UTF8")
End Sub
