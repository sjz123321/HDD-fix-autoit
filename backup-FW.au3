;此脚本是SATA1
#include <StringConstants.au3>
Func calc_lines($text)
	Local $aLines = StringSplit($Text, @LF, $STR_ENTIRESPLIT)
	; 如果最后一行为空，需要排除掉
	Local $iLineCount = $aLines[0]
	If $iLineCount > 0 And $aLines[$iLineCount] = "" Then
		$iLineCount -= 1
	EndIf
	Return $iLineCount
EndFunc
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
	MsgBox(64, "提示", "未进入维修模式")
Else
	$hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
	;MsgBox(64, "句柄", "[" & $hWnd & "]")
	If $hWnd = "" Then
		MsgBox(48, "警告", "句柄读取成功，但窗体可能已关闭,已清理临时文件！")
		FileDelete($sLockPath);
		Exit
    EndIf
    WinActivate("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
	WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
EndIf
update_status("busy")
Local $aPos = WinGetPos($hWnd)
WinActivate($hWnd)
WinWaitActive($hWnd)
 Sleep(3000)
 ;获取磁盘信息
 ;ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:Identify]")
 ;点击备份
 ;Sleep(10000)
 while 1
	ControlClick($hWnd, "", "[CLASS:TBitBtn; INSTANCE:8]")
	Sleep(1000)
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")		
	if calc_lines($sText) > 1 Then
		ExitLoop
	EndIf
 WEnd
 While 1
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	local $loop_cnt = 0
	If StringInStr($sText, "PROCESS FINISHED") Then
		update_status("Backup success")
		ExitLoop
	EndIf
	Sleep(500)
	$loop_cnt = $loop_cnt + 1
	If $loop_cnt > 120 Then
		update_status("Backup timeout")
		MsgBox(64,"ERROR","备份超时!")
		ExitLoop
	EndIf
 WEnd