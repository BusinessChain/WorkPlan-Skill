@echo off
cd /d "%~dp0"
robocopy "%USERPROFILE%\.claude\hooks" "global\hooks" /MIR >nul
copy /y "%USERPROFILE%\.claude\CLAUDE.md" "global\" >nul
copy /y "%USERPROFILE%\.claude\settings.json" "global\" >nul
if not exist "global\repos" mkdir "global\repos"
copy /y "%USERPROFILE%\source\repos\CLAUDE.md" "global\repos\" >nul
git add -A
git commit -m "Update %date% %time%"
git push
pause
