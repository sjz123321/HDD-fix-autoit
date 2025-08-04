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
Sleep(300)
WinActivate($hWnd)
Send("!{F4}")
update_status("vcr recorded")
;Send("This is some text.")
;WinClose("无标题 - 记事本")
;WinWaitActive("Notepad", "Save")
;WinWaitActive("Notepad", "Do you want to save") ; When running under Windows XP
;[CLASS:TStaticText; INSTANCE:5]