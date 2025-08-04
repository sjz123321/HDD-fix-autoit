;SATA1
#include <StringConstants.au3>							  
Global $STATUS_FILE = @ScriptDir & "\\SATA1.status"
Global $OtherStatus = [ _
    "..\\SATA1\\SATA1.status", _
    "..\\SATA3\\SATA3.status", _
    "..\\SATA4\\SATA4.status" _
]
Func calc_lines($text)
	Local $aLines = StringSplit($text, @LF, $STR_ENTIRESPLIT)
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

Local $aPos = WinGetPos($hWnd)
WinActivate($hWnd)
WinWaitActive($hWnd)
Local $content = FileRead($STATUS_FILE)
If StringStripWS($content, 3) <> "Formating" Then
	update_status("busy")
	;清除日志
	ControlClick($hWnd, "", "[CLASS:TBitBtn; INSTANCE:20]")
	Sleep(500)
	WinWaitActive("Confirm")
	WinActivate("Confirm")
	;按回车
	Send("{ENTER}")
	Sleep(1000)
	;G->P + 清除SMART
	while 1
		ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:G->P+SMT Clear]")
		Sleep(1000)
		Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")		
		if calc_lines($sText) > 1 Then
			ExitLoop
		EndIf
	WEnd
	While 1
		Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
		local $loop_cnt = 0
		If ControlCommand($hwnd, "", "[CLASS:TBitBtn; TEXT:Stop]", "IsEnabled", "") = 0 Then
			If StringInStr($sText, "Clear SMART------------- Task completed") Then
				update_status("G->P success")
				ExitLoop
			EndIf
			If $loop_cnt > 120 Then
				update_status("G->P failed")
				MsgBox(64,"ERROR","G转P失败!")
				Exit
			EndIf
		Else
			If $loop_cnt > 120 Then
				update_status("G->P timeout")
				MsgBox(64,"ERROR","G转P超时!")
				Exit
			EndIf
		EndIf
		Sleep(500)
		$loop_cnt = $loop_cnt + 1
	WEnd
	Sleep(3000)
	;点击格式化
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:Fmt Trans Opt.]")
	;等待窗体
	WinWaitActive("Format & Translator Options")
	local $fmt_window = WinGetHandle("Format & Translator Options")
	;选择带LBA格式化
	ControlClick($fmt_window, "", "[CLASS:TGroupButton; INSTANCE:2]")
	Sleep(1000)
	;点击OK
	ControlClick($fmt_window, "", "[CLASS:TBitBtn; INSTANCE:2]")
	;等待格式化窗体
	WinWaitActive("Format HDD 1")
	$fmt_window = WinGetHandle("Format HDD 1")
	Local $text = ControlGetText($fmt_window, "", "[CLASS:TEdit; INSTANCE:5]")
	; 转换为长整型并加1
	Local $num = Number($text)
	$num += 1
	;MsgBox(64, "提示", $num)
	; 写回控件
	ControlSetText($fmt_window, "", "[CLASS:TEdit; INSTANCE:5]", $num)
	Sleep(500)
	ControlClick($fmt_window, "", "[CLASS:TBitBtn; INSTANCE:2]")
	;等待格式化完成
	update_status("Formating")
EndIf
Global $wait_time = 0
Local $wait_time = 0
Local $pattern = '10\d,\d{2}%'
; 注意：用单引号可以少写一次转义

; —— 循环开始 —— 
While True
    ; 1）取最新日志文本
    Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")

    ; 2）判断“停止”按钮是否仍可用
    Local $enabled = ControlCommand($hWnd, "", "[CLASS:TBitBtn; TEXT:Stop]", "IsEnabled", "")
    If $enabled = 0 Then
        ; 按钮已不可用，说明格式化结束
        If StringRegExp($sText, $pattern) Then
            update_status("Format success")
        Else
            update_status("Format abort,ERROR MAX")
        EndIf
        ExitLoop
    EndIf

    ; 3）加个短暂停，避免 CPU 飙高
    Sleep(500)

    ; 4）超时保护：等待超过 1200 次（≈10 分钟），则认为死循环，跑低格脚本并退出
    $wait_time += 1
    If $wait_time >= 1200 Then
        Run(@AutoItExe & ' "' & @ScriptDir & '\auto-llf.au3"')
        ExitLoop    ; 或者用 Exit 彻底退出脚本
    EndIf
WEnd
;MsgBox(64, "提示", "格式化完成")