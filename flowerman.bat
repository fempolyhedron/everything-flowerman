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
        echo MsgBox "DELTARUNE is not installed at %installDir%. Select another folder.", vbCritical, "Install Error"
    )

    cscript //nologo "!errVBS!"
    del "!errVBS!"
    goto getdir
)

del "%vbsFile%"

if exist "%mus%\musicmod_installed.txt" (
    set "errVBS=%TEMP%\music_installer_error.vbs"

    > "!errVBS!" (
        echo MsgBox "The music mod is already installed. Use uninstall.bat first", vbOKOnly+vbCritical, "Install Error"
    )

    cscript //nologo "!errVBS!"
    del "!errVBS!"
    exit /b
)

set "confirmVBS=%TEMP%\music_installer_confirm.vbs"

> "%confirmVBS%" (
    echo res = MsgBox^("This will attempt to replace all the files in 'mus' folder. The original music files will be renamed to _NAME. You can use the uninstaller to revert this change. Proceed?", vbYesNo+vbQuestion, "Confirm Install"^)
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
        echo Replacing "!mus!\!f!"
        copy /y "!mus!\!f!" "!mus!\_!f!" > nul && del "!mus!\!f!" && copy /y "!mus!\Flowerman_Arrangement.ogg" "!mus!\!f!" > nul
    ))))))))
)

>"%mus%\musicmod_installed.txt" echo flowerman 

echo Done

set "doneVBS=%TEMP%\music_installer_done.vbs"
> "%doneVBS%" (
    echo MsgBox "Installation Complete.", vbOKOnly+vbInformation, "Install Finished"
)
cscript //nologo "%doneVBS%"
del "%doneVBS%"