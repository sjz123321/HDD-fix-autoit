#include <StringConstants.au3>
WinWaitActive("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
Local $hWnd = WinGetHandle("[REGEXPTITLE:.*F110|F102.*]","Cylinder")
Local $aPos = WinGetPos($hWnd)
WinActivate($hWnd)
WinWaitActive($hWnd)
Local $sText = ControlGetText($hWnd, "", "[CLASS:TRichEdit; INSTANCE:1]")
; 将文本按行拆分成数组
Local $aLines = StringSplit($sText, @LF, $STR_ENTIRESPLIT)

; 如果最后一行为空，需要排除掉
Local $iLineCount = $aLines[0]
If $iLineCount > 0 And $aLines[$iLineCount] = "" Then
    $iLineCount -= 1
EndIf

MsgBox(0, "行数统计", "共 " & $iLineCount & " 行")