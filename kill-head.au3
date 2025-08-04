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

if Number($CmdLine[0]) < 1 Then
	MsgBox(0,"错误","参数不足")
	Exit	
EndIf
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
;killhead 菜单
ControlClick($hWnd, "", "[CLASS:TBitBtn; INSTANCE:30]")
while True
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	If StringInStr($sText, "Read FEAT") Then
		WinWaitActive("Head Cut")
		ExitLoop
	EndIf
	Sleep(500)
WEnd
Local $kill_window=WinGetHandle("Head Cut")
Local $aPos = WinGetPos($kill_window)
local $head_y=190
local $head_0x=110
local $head_step=40
local $max_head=9

MouseClick("left",$aPos[0]+$head_0x+Number($CmdLine[1])*$head_step,$aPos[1]+$head_y,1)
Sleep(500)
update_status("killing head")
;ControlClick($kill_window, "", "[CLASS:TBitBtn; TEXT:OK]")
MsgBox(0,"h","hhhh")
local $time_stamp = 0
while True
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	If StringInStr($sText, "aaaaaaaaaaaaaa") Then
		update_status("head killed")
		ExitLoop
	EndIf
	Sleep(1000)
	time_stamp+=1
	if $time_stamp >=600 Then
		update_status("kill head timeout")
	EndIf
WEnd

