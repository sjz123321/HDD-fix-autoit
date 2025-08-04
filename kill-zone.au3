;SATA1
Func update_status($sContent)
	local $sFilePath = @ScriptDir & "\\SATA1.status"
    ; 打开文件（模式2=覆盖写入）
    Local $hFile = FileOpen($sFilePath, 2)
    If $hFile = -1 Then
        ; 写入错误日志（可选）
        ConsoleWrite("! 错误：无法打开文件 '" & $sFilePath & "' 进行写入" & @CRLF)
        Return False
    EndIf
    
    ; 写入内容
    FileWrite($hFile, $sContent)
    
    ; 关闭文件句柄
    FileClose($hFile)
    
    Return True
EndFunc

Local $sLockPath = @ScriptDir & "\\SATA1.lock"
Local $hWnd = ""
If Not FileExists($sLockPath) Then
	MsgBox(64, "提示", "Sediv未打开 或 未检测到SATA1")
	Exit
Else
	$hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
	If $hWnd = "" Then
		MsgBox(48, "警告", "句柄读取成功，但窗体可能已关闭,已清理临时文件！")
		FileDelete($sLockPath);
		Exit
    EndIf
	WinActivate("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
	WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
EndIf
update_status("busy")
;Zone 菜单
Send("!{Z}")
Sleep(500)
Send("{UP}")
Sleep(200)
 Send("{ENTER}")
While 1
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	local $loop_cnt = 0
	If StringInStr($sText, "P-List Read") Then
		ExitLoop
	EndIf
	Sleep(500)
	$loop_cnt = $loop_cnt + 1
	If $loop_cnt > 40 Then
		update_status("Get zone info failed")
		MsgBox(64,"ERROR","Get zone info failed!")
		ExitLoop
	EndIf
 WEnd
WinWaitActive("[CLASS:TfrmTHitachiZoneARM]")
$zone_window = WinGetHandle("[CLASS:TfrmTHitachiZoneARM]")
ControlClick($zone_window, "", "[CLASS:TBitBtn; TEXT:Load Victoria Log File]")
WinWaitActive("打开")
Sleep(200)
Send("D:\vcrlog\SATA1.txt")
Sleep(500)
Send("{ENTER}")
ControlClick($zone_window, "", "[CLASS:TBitBtn; TEXT:Cut MiniZone]")
;update_status("cutting zone")
While 1
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	local $loop_cnt = 0
	If StringInStr($sText, "TransRecalc Recalc!") Then
		while 1
			local $status = ControlCommand($hwnd, "", "[CLASS:TBitBtn; TEXT:Stop]", "IsEnabled", "")
			If $status = 0 Then
				ExitLoop
			EndIf
			Sleep(100)
		WEnd
		Sleep(8000)
		Local $notify_w = WinGetHandle("[CLASS:TMessageForm]")
		If $notify_w <> "" Then
			Send("{ENTER}")
		EndIf
		Sleep(8000)
		Local $zone_w = WinGetHandle("[CLASS:TfrmTHitachiZoneARM]")
		If $zone_w <> "" Then
			Send("!{F4}")
		EndIf			
		ExitLoop
	ElseIf StringInStr($sText, "Finished Error!") Then
		update_status("cutting zone Finished Error!")
		MsgBox(64,"ERROR","cutting zone Finished Error!")
		update_status("cutting zone timeout!")
		Exit
	EndIf
	Sleep(500)
	$loop_cnt = $loop_cnt + 1
	If $loop_cnt > 12000 Then
		update_status("cutting zone timeout!")
		MsgBox(64,"ERROR","cutting zone timeout!")
		Exit
	EndIf
 WEnd
;ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:MPU Reset]")
Sleep(5000)
update_status("zone cuted")