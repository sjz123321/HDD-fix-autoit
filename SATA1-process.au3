; === SATA1-process.au3 ===

; ========== 参数定义 ==========
Global Const $SATA_ID = "SATA1"
Global Const $BASE_PATH = @ScriptDir & "\\"
Global Const $STATUS_FILE = $BASE_PATH & $SATA_ID & ".status"
Global Const $INI_FILE = $BASE_PATH & $SATA_ID & "-config.ini"

Global $VCR_PATH = IniRead($INI_FILE, "config", "VCR_PATH", "")
Global $IS_BACKUP = IniRead($INI_FILE, "config", "is_backup", "0")
Global $IS_LOCKPORT = IniRead($INI_FILE, "config", "lockport", "0")

Global $Loop_llf = IniRead($INI_FILE, "config", "Loop_llf", "0")
Global $Loop_scan = IniRead($INI_FILE, "config", "Loop_scan", "0")
Global $Loop_killzone = IniRead($INI_FILE, "config", "Loop_killzone", "0")

Global $OtherStatus = [ _
    "..\\SATA2\\SATA2.status", _
    "..\\SATA3\\SATA3.status", _
    "..\\SATA4\\SATA4.status" _
]

; ========== 函数定义 ==========
Func WaitStatus($expected)
    While 1
        Local $content = FileRead($STATUS_FILE)
        If StringStripWS($content, 3) = $expected Then Return True
        Sleep(500)
    WEnd
    Return False
EndFunc

Func WaitStatusIn($expectedArray)
    While 1
        Local $content = StringStripWS(FileRead($STATUS_FILE), 3)
        For $i = 0 To UBound($expectedArray) - 1
            If $content = $expectedArray[$i] Then Return $content
        Next
        Sleep(500)
    WEnd
    Return ""
EndFunc

Func WaitNotBusy()
    While 1
        Local $busy = False
        For $i = 0 To UBound($OtherStatus) - 1
            If FileExists($OtherStatus[$i]) Then
                Local $txt = StringStripWS(FileRead($OtherStatus[$i]), 3)
                If $txt = "busy" Then
                    $busy = True
                    ExitLoop
                EndIf
            EndIf
        Next
        If Not $busy Then ExitLoop
        Sleep(500)
    WEnd
EndFunc

Func DeleteFolderRecursive($path)
    If FileExists($path) Then
        DirRemove($path, 1)
    EndIf
EndFunc

Func CopyVCRLogIfNecessary()
    Local $log = $VCR_PATH & "\\eventlog.txt"
    If Not FileExists($log) Then Return "no_log"

    Local $fh = FileOpen($log, 0)
    If $fh = -1 Then Return "log_open_error"

    Local $foundUNC = False, $foundWarning = False, $foundBlock = False

    While 1
        Local $line = FileReadLine($fh)
        If @error Then ExitLoop
        If StringInStr($line, "UNC",1) Then $foundUNC = True
        If StringInStr($line, "Warning",1) Then $foundWarning = True
        If StringInStr($line, ": Block start",1) Then $foundBlock = True
    WEnd

    FileClose($fh)

    If $foundUNC Or $foundWarning Then
        FileCopy($log, "D:\\vcrlog\\" & $SATA_ID & ".txt", 9)
        Return "copied"
    ElseIf $foundBlock Then
        Return "block"
    Else
        Return "clean"
    EndIf
EndFunc

; ========== 主流程开始 ==========

If $VCR_PATH = "" Then
    MsgBox(16, "错误", "VCR_PATH 未设置！")
    Exit
EndIf

; step 1: lock-port
If	$IS_LOCKPORT = "1" Then
	WaitNotBusy()
	;MsgBox(64,"ERROR","adfgsdfgs")
	RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\lock-port.au3"')
	Local $arr[2] = ["into repair mode", "Wrong Family"]
	Local $result =WaitStatusIn($arr)
	;MsgBox(64,"ERROR",$result)
	If $result = "Wrong Family" Then 
		Exit
	EndIf
EndIf
; step 2: backup-FW (可选)
If $IS_BACKUP = "1" Then
    WaitNotBusy()	
    RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\backup-FW.au3"')	
	Local $arr[2] = ["Backup success", "Backup timeout"]
	Local $result =WaitStatusIn($arr)
    If $result = "Backup timeout" Then 
		Exit
	EndIf
    If $result <> "Backup success" Then 
		Exit
	EndIf
EndIf

; ========== 循环步骤 ==========
While True
	For $i = 1 To 3
		; 1. LLF
		If Int($Loop_llf) = $i Then
			WaitNotBusy()
			RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\auto-llf.au3"')
			Sleep(500)
			Local $arr[2] = ["Format success", "Format abort,ERROR MAX"]
			Local $result =WaitStatusIn($arr)
			If $result = "Format abort,ERROR MAX" Then 
				Exit
			EndIf
			If $result = "Format success" Then 
				ContinueLoop
			EndIf
		EndIf
	
		; 2. scan
		If Int($Loop_scan) = $i Then
			WaitNotBusy()
			RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\autovcr.au3"')
			;MsgBox(64, "提示", "ininin")
			Sleep(500)
			Local $ar[1] = ["vcr log saved"]
			WaitStatusIn($ar)				
			Local $scan_result = CopyVCRLogIfNecessary()
			;MsgBox(64, "提示", $scan_result)
			Select
				Case $scan_result = "copied"
					; 正常继续
				Case $scan_result = "block"
					; 需要再LLF+SCAN后退出
					WaitOtherPortsFree()
					RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\auto-llf.au3"')
					Local $arr[2] = ["Format success", "Format abort,ERROR MAX"]
					Local $result =WaitStatusIn($arr)
					If $result = "Format abort,ERROR MAX" Then Exit
					If $result <> "Format success" Then Exit
					WaitOtherPortsFree()
					RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\autovcr.au3"')
					Sleep(5000)
					$result = WaitStatus("vcr log saved")
					FileWrite($STATUS_FILE, "repair success type2")	
					RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\return-page1.au3"')
					Sleep(5000)
					Exit
				Case $scan_result = "clean"
					FileWrite($STATUS_FILE, "repair success type1")
					RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\return-page1.au3"')
					Sleep(5000)
					Exit
			EndSelect
			
		EndIf
	
		; 3. killzone
		If Int($Loop_killzone) = $i Then
			WaitNotBusy()
			RunWait(@AutoItExe & ' "' & $BASE_PATH & '\\kill-zone.au3"')
			While 1
				Local $arrr[3] = ["zone cuted", "cutting zone timeout!", "Get zone info failed"]
				$result = WaitStatusIn($arrr)
				If $result = "cutting zone timeout!" Or $result = "Get zone info failed" Then 
					Exit
				EndIf
				If $result = "zone cuted" Then
					DeleteFolderRecursive($VCR_PATH)
					ContinueLoop
				EndIf
			WEnd
		EndIf
	Next
    ; 只执行一轮循环
    ;ExitLoop
WEnd
