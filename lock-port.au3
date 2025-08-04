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
	;获取窗体句柄
	WinActivate("[REGEXPTITLE:.*Hitach.*]","IDE/SATA")
	WinWaitActive("[REGEXPTITLE:.*Hitach.*]","IDE/SATA")
	$hWnd = WinGetHandle("[REGEXPTITLE:.*Hitach.*]","IDE/SATA")

	; 创建锁文件
	FileClose(FileOpen($sLockPath, 2)) ; 模式2创建空文件
	;MsgBox(64, "句柄", "[" & $hWnd & "]")
Else
	$hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]","IDE/SATA")
	;MsgBox(64, "句柄", "[" & $hWnd & "]")
	Sleep(500)
	If $hWnd = "" Then
		MsgBox(48, "警告", "句柄读取成功，但窗体可能已关闭,已清理临时文件！")
		FileDelete($sLockPath);
		Exit
    EndIf
	;MsgBox(64, "句柄", "1")
    WinActivate("[REGEXPTITLE:.*F110|F102.*]","IDE/SATA")
	WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","IDE/SATA")
	;MsgBox(64, "句柄", "2")
EndIf
update_status("busy")
;MsgBox(64, "句柄", "3")
Local $aPos = WinGetPos($hWnd)
WinActivate($hWnd)
WinWaitActive($hWnd)
ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:IDE]")
Local $SATA_x = 662
Local $SATA1_y = 128
Local $SATA2_y = 145
Local $SATA3_y = 162
Local $SATA4_y = 180





MouseClick("left",$aPos[0]+$SATA_x,$aPos[1]+$SATA1_y,2)
Sleep(500)
;set按钮
ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:&Select]")
Sleep(500)
;detect按钮
ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:Detect]")
Sleep(2000)
;是否detect失败
Local $error_w = WinGetHandle("[CLASS:TMessageForm]")

 If $error_w <> "" Then
	ControlClick($error_w, "", "[CLASS:TButton; INSTANCE:1]")
	update_status("Auto-detect error") 
	MsgBox(64,"错误","请手选型号并点击OK后再点击次对话框")
 Else
	;点击OK
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:OK]")
 EndIf
 Sleep(5000)
 ;清除旧日志
 ControlClick($hWnd, "", "[CLASS:TBitBtn; INSTANCE:20]")
 Sleep(500)
 WinWaitActive("Confirm")
 WinActivate("Confirm")
 ;按回车
 Send("{ENTER}")
 Sleep(1000)
 ;获取磁盘信息
while 1
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:Identify]")
	Sleep(1000)
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")		
	if calc_lines($sText) > 1 Then
		ExitLoop
	EndIf
WEnd
 ;等待到OK
 While 1
	Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
	local $loop_cnt = 0
	If StringInStr($sText, "Data..................................................... OK") Then
		ExitLoop
	EndIf
	If StringInStr($sText, "RSVD - Present in Map!") Then
		ExitLoop
	EndIf
	Sleep(500)
	$loop_cnt = $loop_cnt + 1
	If $loop_cnt > 40 Then
		update_status("Wrong Family")
		MsgBox(64,"ERROR","NOT init!")
		ExitLoop
	EndIf
 WEnd
 update_status("into repair mode")