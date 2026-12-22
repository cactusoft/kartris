@echo off
setlocal
cls
ECHO ------------------------------
ECHO KARTRIS ZIP PREPARATION SCRIPT
ECHO ------------------------------
pause

REM Anchor to the parent of the folder containing this .bat (adjust if the script lives elsewhere)
pushd "%~dp0.."
set "SOURCE_ROOT=%CD%"
set "DEST_ROOT=C:\CleanKartris"
set "DEST_KARTRIS=%DEST_ROOT%\Kartris"
set "LOG_FILE=%DEST_ROOT%\KartrisDumpLogFile.txt"

ECHO **
ECHO TRYING TO REMOVE %DEST_ROOT% IF IT ALREADY EXISTS...
IF EXIST "%DEST_ROOT%" rd "%DEST_ROOT%" /S /Q
mkdir "%DEST_ROOT%" 2>nul
ECHO DONE!

ECHO **
ECHO DUMPING KARTRIS FILES TO %DEST_KARTRIS%...
IF NOT EXIST "%SOURCE_ROOT%\Kartris\" (
    ECHO ERROR: Could not find "%SOURCE_ROOT%\Kartris". Check where this .bat is located.
    popd
    pause
    exit /b 1
)

REM /E copies subdirectories including empty ones; /R:1 /W:1 avoids long hangs on locked files
robocopy "%SOURCE_ROOT%\Kartris" "%DEST_KARTRIS%" /E /NFL /NDL /NP /R:1 /W:1 /LOG:"%LOG_FILE%"
IF %ERRORLEVEL% GEQ 8 (
    ECHO ERROR: robocopy failed with code %ERRORLEVEL%. See "%LOG_FILE%".
    popd
    pause
    exit /b %ERRORLEVEL%
)
ECHO DONE!

popd
cd /d "%DEST_KARTRIS%" || (
    ECHO ERROR: Could not enter "%DEST_KARTRIS%".
    pause
    exit /b 1
)

ECHO **
IF EXIST "%DEST_KARTRIS%\_PrepareKartrisZip.bat" del "%DEST_KARTRIS%\_PrepareKartrisZip.bat" /Q
IF EXIST "%DEST_KARTRIS%\vwd.webinfo" del "%DEST_KARTRIS%\vwd.webinfo" /Q
IF EXIST "%DEST_KARTRIS%\website.publishproj" del "%DEST_KARTRIS%\website.publishproj" /Q

ECHO **
ECHO CLEANING ERROR LOGS...
IF EXIST "%DEST_KARTRIS%\Uploads\Logs\Errors" rd "%DEST_KARTRIS%\Uploads\Logs\Errors" /S /Q
ECHO DONE!

ECHO **
ECHO REMOVING TFS CACHE FILES...
FOR %%D IN ("$tf" "$tf1" "$tf2" "$tf3") DO (
    IF EXIST "%DEST_KARTRIS%\%%~D" rd "%DEST_KARTRIS%\%%~D" /S /Q
)
ECHO DONE!

ECHO REMOVING GIT AND VS FILES...
IF EXIST "%DEST_KARTRIS%\.git" rd "%DEST_KARTRIS%\.git" /S /Q
IF EXIST "%DEST_KARTRIS%\.vs" rd "%DEST_KARTRIS%\.vs" /S /Q
IF EXIST "%DEST_KARTRIS%\.gitignore" del "%DEST_KARTRIS%\.gitignore" /Q
IF EXIST "%DEST_KARTRIS%\.gitattributes" del "%DEST_KARTRIS%\.gitattributes" /Q

ECHO REMOVING OTHER CRUFT...
IF EXIST "%DEST_KARTRIS%\kartris.sln" del "%DEST_KARTRIS%\kartris.sln" /Q
IF EXIST "%DEST_KARTRIS%\WebEssentials2015-Settings.json" del "%DEST_KARTRIS%\WebEssentials2015-Settings.json" /Q
ECHO DONE!

ECHO **
ECHO REMOVING SAMPLE MEDIA FILES...
IF EXIST "%DEST_KARTRIS%\Uploads\Media" del "%DEST_KARTRIS%\Uploads\Media\*.*" /Q
IF EXIST "%DEST_KARTRIS%\Uploads\Logs\README.txt" (
    IF NOT EXIST "%DEST_KARTRIS%\Uploads\Media" mkdir "%DEST_KARTRIS%\Uploads\Media" 2>nul
    copy /Y "%DEST_KARTRIS%\Uploads\Logs\README.txt" "%DEST_KARTRIS%\Uploads\Media\README.txt" >nul
)
ECHO DONE!

ECHO **
IF EXIST "%DEST_KARTRIS%\uploads\resources\*.bak" del "%DEST_KARTRIS%\uploads\resources\*.bak" /Q
IF EXIST "%DEST_KARTRIS%\uploads\resources\*UpdateData*.sql" del "%DEST_KARTRIS%\uploads\resources\*UpdateData*.sql" /Q
IF EXIST "%DEST_KARTRIS%\uploads\resources\UpdateSQL.sql" del "%DEST_KARTRIS%\uploads\resources\UpdateSQL.sql" /Q
ECHO DONE!

ECHO **
ECHO Copying default WPI files...
IF EXIST "%DEST_KARTRIS%\DefaultBuildFiles" (
    robocopy "%DEST_KARTRIS%\DefaultBuildFiles" "%DEST_ROOT%" /E /NFL /NDL /NP /R:1 /W:1 >nul
    IF EXIST "%DEST_KARTRIS%\DefaultBuildFiles\Kartris\web.config.default" (
        copy /Y "%DEST_KARTRIS%\DefaultBuildFiles\Kartris\web.config.default" "%DEST_KARTRIS%\web.config" >nul
    )
)
ECHO DONE!

ECHO **
ECHO Deleting DefaultBuildFiles folder...
IF EXIST "%DEST_KARTRIS%\DefaultBuildFiles" rd "%DEST_KARTRIS%\DefaultBuildFiles" /S /Q
ECHO DONE!

ECHO **
ECHO Deleting packages folder...
IF EXIST "%DEST_KARTRIS%\packages" rd "%DEST_KARTRIS%\packages" /S /Q
ECHO DONE!

ECHO **
ECHO -----------------------------------------------------
ECHO Files inside "%DEST_ROOT%\" ready for zipping! =)
ECHO Log saved to "%LOG_FILE%"
ECHO -----------------------------------------------------
pause
endlocal