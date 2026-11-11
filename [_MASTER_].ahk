#Requires AutoHotkey v2.0+

childScripts := [
    "C:\tools\ahk\WindowsDictation.ahk",
    "C:\tools\ahk\beepsOnenote.ahk",
    "C:\tools\ahk\beepsYoutube.ahk",
    "C:\tools\ahk\beepsVSCode.ahk",
    "C:\tools\ahk\OverdriveStayAwake.ahk",
    ; "C:\tools\ahk\vscodeVignetteOveruse.ahk", ; experimental
    "C:\tools\ahk\MultiMonitorToggle_stateful.ahk",
    "C:\tools\ahk\MouseNavigationChords_mmb•lmb.ahk",
    "C:\tools\ahk\MouseNavigationOneNoteSearch_rmb,lmb.ahk",
    "C:\tools\ahk\OneNoteFormatHotkeys.ahk",
    "C:\tools\ahk\MouseMiddleRightLeftClick.ahk",
    "C:\tools\ahk\SymbolHotkeys.ahk",
    "C:\tools\ahk\StremioBoostVolume.ahk",
    "C:\tools\ahk\MouseScrollZoom.ahk",
    "C:\tools\ahk\TextScaleResetWindows.ahk",
    "C:\tools\ahk\PhotosWheelBrowse.ahk",
    "C:\tools\ahk\SuppressAccidentalHotkeys.ahk",

    ;; buggy
    ; "C:\tools\ahk\BetterHistory.ahk",
    ; "C:\tools\ahk\PhotosZoomKeys.ahk"
]

; Launch all scripts initially
for script in childScripts
    Run(script, , "Hide")

; Reload all on Ctrl+Alt+R
^!r:: {
    for script in childScripts {
        ; Close any old copies
        RunWait("taskkill /FI `"WINDOWTITLE eq " script " - AutoHotkey v2`" /F", , "Hide")

        ; Relaunch
        Run(script, , "Hide")
    }
    MsgBox("Scripts reloaded.")
}
