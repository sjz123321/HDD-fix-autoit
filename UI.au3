#include <GUIConstantsEx.au3>
#include <WindowsConstants.au3>
#include <Array.au3>
#include <File.au3>
#include <GUIComboBox.au3>
#include <Date.au3>

Global $lastRunning = False
Global $lastStatus = ""
Global $port = "SATA1"
Global $statusFile = @ScriptDir & "\\" & $port & ".status"
Global $configFile = @ScriptDir & "\\" & $port & "-config.ini"
Global $runningFile = @ScriptDir & "\\" & $port & ".runing"

Global $hGUI = GUICreate("SATA1", 800, 550)

; ===== 顶部部分 =====
GUICtrlCreateLabel("端口号：", 20, 20, 60)
GUICtrlCreateLabel($port, 90, 20, 100)

GUICtrlCreateLabel("运行状态：", 200, 20, 80)
Global $lblStatus = GUICtrlCreateLabel("unknown", 290, 20, 200)

Global $lockport = GUICtrlCreateCheckbox("锁定端口", 480, 20, 100)

Global $chkBackup = GUICtrlCreateCheckbox("备份固件", 680, 20, 100)

GUICtrlCreateLabel("VCR路径：", 20, 60, 60)
Global $txtVCR = GUICtrlCreateInput("", 90, 60, 500, 24)

Global $btnGetVCR = GUICtrlCreateButton("获取VCR路径", 610, 60, 150, 25)

; ===== GroupBox 循环流程 =====
GUICtrlCreateGroup("以下是循环流程", 20, 110, 760, 200)

GUICtrlCreateLabel("转表低格", 100, 150, 80)
Global $cboLLF = GUICtrlCreateCombo("", 200, 150, 100)
GUICtrlSetData($cboLLF, "0|1|2|3|4", "0")

GUICtrlCreateLabel("自动扫描", 100, 190, 80)
Global $cboScan = GUICtrlCreateCombo("", 200, 190, 100)
GUICtrlSetData($cboScan, "0|1|2|3|4", "0")

GUICtrlCreateLabel("自动砍段", 100, 230, 80)
Global $cboKill = GUICtrlCreateCombo("", 200, 230, 100)
GUICtrlSetData($cboKill, "0|1|2|3|4", "0")

GUICtrlCreateGroup("", -99, -99, 1, 1)

; ===== 开始按钮 =====
Global $btnStart = GUICtrlCreateButton("开始执行", 320, 340, 150, 40)

local $VCR_PATH_temp = IniRead($configFile, "config", "VCR_PATH", "")
GUICtrlSetData($txtVCR, $VCR_PATH_temp)

GUISetState(@SW_SHOW)

; ====== 定时器动态刷新状态 ======
AdlibRegister("UpdateStatus", 1000)

While 1
    Switch GUIGetMsg()
        Case $GUI_EVENT_CLOSE
            Exit

        Case $btnGetVCR
            _DisableUI()
            _GetVCRPath()
            _EnableUI()

        Case $btnStart
            _WriteConfig()
            _DisableUI()
            Run(@AutoItExe & ' "' & @ScriptDir & '\\SATA1-process.au3"')
    EndSwitch

    ; === 只在运行状态变化时触发 UI 控件状态变更 ===
    Local $isRunning = FileExists($runningFile)
    If $isRunning <> $lastRunning Then
        If $isRunning Then
            _DisableUI()
        Else
            _EnableUI()
        EndIf
        $lastRunning = $isRunning
    EndIf
WEnd

;While 1
;    Switch GUIGetMsg()
;        Case $GUI_EVENT_CLOSE
;            Exit
;
;        Case $btnGetVCR
;            _DisableUI()
;            _GetVCRPath()
;            _EnableUI()
;
;        Case $btnStart
;            _WriteConfig()
;            _DisableUI()
;            Run(@AutoItExe & @ScriptDir & "\SATA1-process.au3")
;    EndSwitch
;
;    ; 动态监测是否正在运行
;    If FileExists($runningFile) Then
;        _DisableUI()
;    Else
;        _EnableUI()
;    EndIf
;	;Sleep(5)
;WEnd

; ========== 函数定义 ==========


Func UpdateStatus()
    If FileExists($statusFile) Then
        Local $content = StringStripWS(FileRead($statusFile), 3)
        If $content <> $lastStatus Then
            GUICtrlSetData($lblStatus, $content)
            $lastStatus = $content
        EndIf
    Else
        If $lastStatus <> "Not found" Then
            GUICtrlSetData($lblStatus, "Not found")
            $lastStatus = "Not found"
        EndIf
    EndIf
EndFunc
;Func UpdateStatus()
;    If FileExists($statusFile) Then
;        Local $content = FileRead($statusFile)
;        GUICtrlSetData($lblStatus, StringStripWS($content, 3))
;    Else
;        GUICtrlSetData($lblStatus, "Not found")
;    EndIf
;EndFunc

Func _DisableUI()
    GUICtrlSetState($btnGetVCR, $GUI_DISABLE)
    GUICtrlSetState($btnStart, $GUI_DISABLE)
    GUICtrlSetState($chkBackup, $GUI_DISABLE)
	GUICtrlSetState($lockport, $GUI_DISABLE)
    GUICtrlSetState($txtVCR, $GUI_DISABLE)
    GUICtrlSetState($cboLLF, $GUI_DISABLE)
    GUICtrlSetState($cboScan, $GUI_DISABLE)
    GUICtrlSetState($cboKill, $GUI_DISABLE)
EndFunc

Func _EnableUI()
    If Not FileExists($runningFile) Then
        GUICtrlSetState($btnGetVCR, $GUI_ENABLE)
        GUICtrlSetState($btnStart, $GUI_ENABLE)
        GUICtrlSetState($chkBackup, $GUI_ENABLE)
		GUICtrlSetState($lockport, $GUI_ENABLE)
        GUICtrlSetState($txtVCR, $GUI_ENABLE)
        GUICtrlSetState($cboLLF, $GUI_ENABLE)
        GUICtrlSetState($cboScan, $GUI_ENABLE)
        GUICtrlSetState($cboKill, $GUI_ENABLE)
    EndIf
EndFunc

Func _GetVCRPath()
    RunWait(@AutoItExe & ' "' & @ScriptDir & '\\vcr-rec.au3"')

    Local $dirs = _FileListToArray("D:\\VCR\\LOGS", "*", 2)
    If @error Then Return

    ; 排序按修改时间降序
    Local $dirWithTime[1][2] = [[0]]
    For $i = 1 To $dirs[0]
        Local $fullPath = "D:\\VCR\\LOGS\\" & $dirs[$i]
        Local $time = FileGetTime($fullPath, 0, 1)
        If Not @error Then
            ReDim $dirWithTime[UBound($dirWithTime) + 1][2]
            $dirWithTime[0][0] += 1
            $dirWithTime[$dirWithTime[0][0]][0] = $fullPath
            $dirWithTime[$dirWithTime[0][0]][1] = $time
        EndIf
    Next

    _ArraySort($dirWithTime, 1, 1, $dirWithTime[0][0], 1)

    ; 找到文件数≤2的路径
    For $i = 1 To Min(4, $dirWithTime[0][0])
        Local $files = _FileListToArray($dirWithTime[$i][0], "*", 1)
        If @error Or $files[0] <= 2 Then
            GUICtrlSetData($txtVCR, $dirWithTime[$i][0])
            ExitLoop
        EndIf
    Next
EndFunc

Func _WriteConfig()
	Local $islockport = BitAND(GUICtrlRead($lockport), $GUI_CHECKED) ? 1 : 0
    Local $isBackup = BitAND(GUICtrlRead($chkBackup), $GUI_CHECKED) ? 1 : 0
    Local $vcrPath = GUICtrlRead($txtVCR)
    Local $llf = GUICtrlRead($cboLLF)
    Local $scan = GUICtrlRead($cboScan)
    Local $kill = GUICtrlRead($cboKill)

	IniWrite($configFile, "config", "lockport", $islockport)
    IniWrite($configFile, "config", "is_backup", $isBackup)
    IniWrite($configFile, "config", "VCR_PATH", $vcrPath)
    IniWrite($configFile, "config", "Loop_llf", $llf)
    IniWrite($configFile, "config", "Loop_scan", $scan)
    IniWrite($configFile, "config", "Loop_killzone", $kill)
EndFunc

Func Min($a, $b)
    If $a < $b Then Return $a
    Return $b
EndFunc
