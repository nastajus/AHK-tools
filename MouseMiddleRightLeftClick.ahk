#Requires AutoHotkey v2.0
#SingleInstance Force

; Replacement left-click chord for use when the physical left button fails:
;   Hold Middle Mouse, then press Right Mouse -> Left Click
;
; The second press is consumed, so this chord does not open the context menu.
; Middle-click and right-click retain their normal behavior when used alone.
#HotIf GetKeyState("MButton", "P")

RButton::Click "Left"

#HotIf
