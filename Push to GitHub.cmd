@echo off
cd /d "%~dp0"
robocopy "%USERPROFILE%\.claude\hooks" "global\hooks" /MIR >nul
copy /y "%USERPROFILE%\.claude\CLAUDE.md" "global\" >nul
copy /y "%USERPROFILE%\.claude\settings.json" "global\" >nul
git add -A
git commit -m "Update %date% %time%"
git push
pause
