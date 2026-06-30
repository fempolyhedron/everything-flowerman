@echo off

REM shoutouts to NERS
REM yes i stole half of this off keucher/30tbps

setlocal EnableDelayedExpansion

set "vbsFile=%TEMP%\music_installer_select_folder.vbs"

> "%vbsFile%" (
    echo Set objShell = CreateObject^("Shell.Application"^)
    echo Set objFolder = objShell.BrowseForFolder^(0, "Select your DELTARUNE installation folder.", 0, 17^)
    echo If Not objFolder Is Nothing Then WScript.Echo objFolder.Self.Path
)

:getdir
for /f "usebackq delims=" %%I in (`cscript //nologo "%vbsFile%"`) do (
    set "installDir=%%I"
)

if not defined installDir (
    del "%vbsFile%"
    exit /b
)

set "mus=%installDir%\mus"
if not exist "%mus%" (
    set "errVBS=%TEMP%\music_installer_error.vbs"

    > "!errVBS!" (
        echo MsgBox "DELTARUNE is not installed at %installDir%. Select another folder.", vbCritical, "Uninstall Error"
    )

    cscript //nologo "!errVBS!"
    del "!errVBS!"
    goto getdir
)

del "%vbsFile%"

if not exist "%mus%\musicmod_installed.txt" (
    set "errVBS=%TEMP%\music_installer_error.vbs"

    > "!errVBS!" (
        echo MsgBox "The music mod is not installed.", vbOKOnly+vbCritical, "Uninstall Error"
    )

    cscript //nologo "!errVBS!"
    del "!errVBS!"
    exit /b
)

set "confirmVBS=%TEMP%\music_installer_confirm_patch.vbs"

> "%confirmVBS%" (
    echo res = MsgBox^("This will uninstall and change your music files back to what it was before the install. You must have installed first. Proceed?", vbYesNo+vbQuestion, "Confirm Uninstall"^)
    echo WScript.Echo res
)

for /f "usebackq delims=" %%A in (`cscript //nologo "%confirmVBS%"`) do (
    set "choice=%%A"
)
del "%confirmVBS%"

if not "%choice%"=="6" (
    exit /b
)

for %%i in ("%mus%\*") do (
    set "f=%%~nxi"
    if "!f:~0,1!"=="_" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="cyber.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="mansion.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="ch3_karaoke_no_guitar.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="tenna_battle.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="board4_rhythm.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="kris_piano_lower.ogg" ( echo Skipping "!mus!\!f!"
    ) else ( if "!f!"=="Flowerman_Arrangement.ogg" ( echo Skipping "!mus!\!f!"
    ) else (
        echo Uninstalling !mus!\!f!
        del "!mus!\!f!"
        copy /y "!mus!\_!f!" "!mus!\!f!"> nul && del "!mus!\_!f!"
    ))))))))
)

del "%mus%\musicmod_installed.txt"

echo Done

set "doneVBS=%TEMP%\music_installer_done.vbs"
> "%doneVBS%" (
    echo MsgBox "Uninstallation Complete.", vbOKOnly+vbInformation, "Uninstall Finished"
)
cscript //nologo "%doneVBS%"
del "%doneVBS%"