;SATA1
Func update_status($sContent)
	local $sFilePath = @ScriptDir & "\SATA1.status"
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

Local $sLockPath = @ScriptDir & "\SATA1.lock"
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
	update_status("busy")
	WinActivate("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
	WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
EndIf
While 1
    ; 发送 Ctrl+Tab 组合键
    Send("^{TAB}")
    local $loop_cnt = 0
    ; 短暂延迟，让窗口有时间响应
    Sleep(500)
    
    ; 检查目标窗口是否存在
    $hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]", "IDE/SATA")
    If $hWnd <> 0 Then
        ;MsgBox(0, "成功", "找到目标窗口！句柄: " & $hWnd)
		update_status("Next prepared")
        ExitLoop
    EndIf
    $loop_cnt = $loop_cnt + 1
	If $loop_cnt > 120 Then
		ExitLoop
		MsgBox(64,"ERROR","程序错误!")
	EndIf
WEnd
