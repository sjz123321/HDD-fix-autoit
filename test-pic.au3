#include <ScreenCapture.au3>

Func judge_heads($left_x, $left_y, $right_x, $right_y)
    ; 1. 截图到指定路径
    Local $picDir = @ScriptDir & "\pic"
    If Not FileExists($picDir) Then DirCreate($picDir)
    Local $picPath = $picDir & "\head.jpg"
    _ScreenCapture_Capture($picPath, $left_x, $left_y, $right_x, $right_y)

    ; 2. 运行OpenCV批处理脚本处理图片
    RunWait(@ComSpec & ' /k "D:\cvmatch\SATA1.bat"', "", @SW_SHOW)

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

; 需要包含以下UDF
MsgBox(0, "识别结果", "dgadsfg")
Local $result = judge_heads(268, 453, 278, 599)
MsgBox(0, "识别结果", $result)