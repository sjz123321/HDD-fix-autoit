;此脚本是SATA1
#include <StringConstants.au3>
#include <ScreenCapture.au3>
Func kill_head($head_num)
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
	
	MouseClick("left",$aPos[0]+$head_0x+Number($head_num)*$head_step,$aPos[1]+$head_y,1)
	Sleep(500)
	update_status("killing head")
	ControlClick($kill_window, "", "[CLASS:TBitBtn; TEXT:OK]")
	;MsgBox(0,"h","hhhh")
	local $time_stamp = 0
	while True
		Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
		If StringInStr($sText, "Finished") Then
			update_status("head killed")
			ExitLoop
		EndIf
		Sleep(1000)
		time_stamp+=1
		if $time_stamp >=600 Then
			update_status("kill head timeout")
		EndIf
	WEnd
EndFunc
Func return_page2()
	Local $sLockPath = @ScriptDir & "\SATA1.lock"
	Local $hWnd = ""
	If Not FileExists($sLockPath) Then
		MsgBox(64, "提示", "Sediv未打开 或 未检测到SATA1")
		Exit
	Else
		$hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]","CHS Info")
		If $hWnd = "" Then
			MsgBox(48, "警告", "句柄读取成功，但窗体可能已关闭,已清理临时文件！")
			FileDelete($sLockPath);
			Exit
		EndIf
		update_status("busy")
		WinActivate("[REGEXPTITLE:.*F110|F102.*]","CHS Info")
		WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","CHS Info")
	EndIf
	While 1
		; 发送 Ctrl+Tab 组合键
		Send("^{TAB}")
		local $loop_cnt = 0
		; 短暂延迟，让窗口有时间响应
		Sleep(500)
		
		; 检查目标窗口是否存在
		$hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]", "Cylinder")
		If $hWnd <> 0 Then
			;MsgBox(0, "成功", "找到目标窗口！句柄: " & $hWnd)
			update_status("Page 2")
			ExitLoop
		EndIf
		$loop_cnt = $loop_cnt + 1
		If $loop_cnt > 120 Then
			ExitLoop
			MsgBox(64,"ERROR","程序错误!")
		EndIf
	WEnd
EndFunc

Func judge_heads($left_x, $left_y, $right_x, $right_y)
    ; 1. 截图到指定路径
    Local $picDir = @ScriptDir & "\pic"
    If Not FileExists($picDir) Then DirCreate($picDir)
    Local $picPath = $picDir & "\head.jpg"
    _ScreenCapture_Capture($picPath, $left_x, $left_y, $right_x, $right_y)

    ; 2. 运行OpenCV批处理脚本处理图片
    RunWait(@ComSpec & ' /c "D:\cvmatch\SATA1.bat"', "", @SW_HIDE)

    ; 3. 读取SATA1.txt，统计最大行和返回数字
    Local $txtFile = "D:\head\SATA1.txt"
    If Not FileExists($txtFile) Then Return 99

    Local $lines = FileReadToArray($txtFile)
    If @error Then Return 99

    Local $maxValue = 0
    Local $maxLine = -1
    Local $allZero = True
    For $i = 0 To UBound($lines)-1
        Local $val = Number(StringStripWS($lines[$i], 3))
        If $val <> 0 Then $allZero = False
        If $val > $maxValue Then
            $maxValue = $val
            $maxLine = $i
        EndIf
    Next

    If $allZero Then Return 99
    Return $maxLine
EndFunc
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
ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:SCAN UA Opt.]")
WinWaitActive("ATA Options")
Local $ATA_w = WinGetHandle("ATA Options")
ControlClick($ATA_w, "", "[CLASS:TBitBtn; TEXT:OK]")
Sleep(2000)
Local $text = ControlGetText($hWnd, "", "[CLASS:TEdit; INSTANCE:4]")
; 转换为长整型并加1
Local $num = Number($text)
Local $head = 99
local $last_head = 0
local $head_times = 0
For $i =1 To 3
	Local $start_lba= Int($num/3)*($i-1)
	ControlSetText($hWnd, "", "[CLASS:TEdit; INSTANCE:5]", $start_lba)
	Sleep(1000)
	Local $time_stamp=0
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:START]")
	While True
		Sleep(500)
		$time_stamp+=1
		If $time_stamp > 40 Then
			ExitLoop
		EndIf
		local $now_lba = ControlGetText($hWnd, "", "[CLASS:TEdit; INSTANCE:2]")
		If Number($now_lba) - Number($start_lba) > 20000000 Then ;;;;;;;;;;;;;;;;;;;;;;;;;;;;
			ExitLoop
		EndIf
	WEnd
	;MsgBox(0, "结果", "cunzai")
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:STOP]")
	Sleep(5000)
	$head=judge_heads($aPos[0]+229,$aPos[1]+448,$aPos[0]+239,$aPos[1]+594)
	if $head <> 99 Then
		if $head_times == 0 Then
			$last_head = $head
			$head_times+=1
		Else
			if $head == $last_head Then
				$head_times+=1
			EndIf
		EndIf
	EndIf
	ControlClick($hWnd, "", "[CLASS:TBitBtn; TEXT:Clear Result]") ;;;;;;;;;;;;;;;;;;;;;;;;;;;;
	WinWaitActive("Confirm")
	Sleep(500)
	;按回车
	Send("{ENTER}")
Next
if $head_times >= 2 Then
	update_status("detect bad head killing it!!!")
	return_page2()
	kill_head($head)
	;Run(@AutoItExe & ' "' & @ScriptDir & '\kill-head.au3 "' & $head)
Else
	update_status("Unknown bad head")
	MsgBox(0, "警告", "无法判断损坏的磁头")
EndIf