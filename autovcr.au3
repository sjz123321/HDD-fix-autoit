;SATA1
Global $STATUS_FILE = @ScriptDir & "\\SATA1.status"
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
Local $content = FileRead($STATUS_FILE)
If StringStripWS($content, 3) <> "vcr scanning" Then
	Run("D:\\VCR\\Victoria.exe")
	update_status("busy")
	Sleep(5000)
	WinWaitActive("[REGEXPTITLE:.*HDD.*]","自动声学管理")
	Local $hWnd = WinGetHandle("[REGEXPTITLE:.*HDD.*]","自动声学管理")
	Local $aPos = WinGetPos($hWnd)
	WinActivate($hWnd)
	WinWaitActive($hWnd)
	ControlClick($hWnd, "", "[CLASS:TRzGroupButton; INSTANCE:1]")
	ControlClick($hWnd, "", "[CLASS:TRzCheckBox; INSTANCE:17]")
	ControlClick($hWnd, "", "[CLASS:TRzBitBtn; INSTANCE:5]")
	Local $SATA_x = 118
	Local $SATA1_y = 166
	Local $SATA2_y = 190
	Local $SATA3_y = 204
	Local $SATA4_y = 220
	;此脚本是SATA1
	MouseClick("left",$aPos[0]+$SATA_x,$aPos[1]+$SATA1_y,2)
	
	MouseClick("left",$aPos[0]+293,$aPos[1]+91,1)
	Sleep(500)
	
	ControlSetText($hWnd, "", "[CLASS:TComboBox; INSTANCE:2]", 250)
	
	Sleep(500)
	
	MouseClick("left",$aPos[0]+606,$aPos[1]+230,1)
	update_status("vcr scanning")

Else
	WinWaitActive("[REGEXPTITLE:.*F110.*]","缺陷检测")
	MsgBox(64, "提示", "OK！")
	Local $hWnd = WinGetHandle("[REGEXPTITLE:.*F110.*]","缺陷检测")	
EndIf
While 1
    Local $sText = ControlGetText($hWnd, "", "[CLASS:TStaticText; INSTANCE:5]")
    If StringInStr($sText, "100") Then
		;MouseClick("left",$aPos[0]+606,$aPos[1]+230,1)
        ;MsgBox(64, "提示", "进度已达到 1.0%")
		while 1
			local $status = ControlCommand($hwnd, "", "[CLASS:TRzGroupButton; INSTANCE:1]", "IsEnabled", "")
			If $status = 1 Then
				ExitLoop
			EndIf
			Sleep(100)
		WEnd
		update_status("vcr OK")
        ExitLoop
    EndIf

    Sleep(250)
WEnd
WinActivate($hWnd)
Send("!{F4}")
update_status("vcr log saved")
;Send("This is some text.")
;WinClose("无标题 - 记事本")
;WinWaitActive("Notepad", "Save")
;WinWaitActive("Notepad", "Do you want to save") ; When running under Windows XP
;[CLASS:TStaticText; INSTANCE:5]