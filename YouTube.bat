@echo off
setlocal enabledelayedexpansion
title YouTube Video Downloader
color 0F

:: Check if yt-dlp is installed
where yt-dlp >nul 2>nul
if %errorlevel% neq 0 (
    echo.
    echo [ERROR] yt-dlp is not installed or not found in PATH
    echo Please install yt-dlp first by running: pip install yt-dlp
    echo.
    pause
    exit /b 1
)

:: Set download path to your specified folder
set "DOWNLOAD_PATH=%~dp0"

:: Create download folder if it doesn't exist
if not exist "%DOWNLOAD_PATH%" (
    mkdir "%DOWNLOAD_PATH%"
)

:main
cls
echo ====================================
echo       YouTube Video Downloader
echo ====================================
echo.
echo Options:
echo 0. Main Menu
echo 1. Best Quality (MP4)
echo 2. Audio Only (MP3)
echo 3. Download Playlist
echo 4. Custom Quality
echo 5. Batch URL Download
echo 6. Open Download Folder
echo 7. Download Channel Videos
echo 8. Download Specific Time Segment
echo X. Exit
echo.
set /p choice="Choose an option (0-8, X): "

if "%choice%"=="0" goto main
if "%choice%"=="1" goto best_quality
if "%choice%"=="2" goto audio_only
if "%choice%"=="3" goto playlist
if "%choice%"=="4" goto custom_quality
if "%choice%"=="5" goto batch_download
if "%choice%"=="6" goto open_folder
if "%choice%"=="7" goto channel_download
if "%choice%"=="8" goto time_segment
if /i "%choice%"=="X" goto exit
goto main

:best_quality
cls
echo ====================================
echo    Download Best Quality Video
echo ====================================
echo.
set /p url="Paste YouTube URL here (or press 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto best_quality
)

cd /d "%DOWNLOAD_PATH%"
echo.
echo Downloading video in maximum quality with thumbnail...

yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best" ^
 --merge-output-format mp4 --embed-thumbnail --add-metadata ^
 --sleep-interval 1 --max-sleep-interval 5 --ignore-errors --no-warnings "%url%"

echo.
echo Press any key to return to main menu...
pause
goto main

:audio_only
cls
echo ====================================
echo    Download Audio Only (MP3)
echo ====================================
echo.
set /p url="Paste YouTube URL here (or press 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto audio_only
)

cd /d "%DOWNLOAD_PATH%"
echo.
echo Downloading audio with thumbnail...

yt-dlp -x --audio-format mp3 --audio-quality 0 ^
 --embed-thumbnail --add-metadata ^
 --sleep-interval 1 --max-sleep-interval 5 --ignore-errors --no-warnings "%url%"

echo.
echo Press any key to return to main menu...
pause
goto main

:playlist
cls
echo ====================================
echo      Download Playlist
echo ====================================
echo.
set /p url="Enter playlist URL (or 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto playlist
)

for /f "tokens=*" %%i in ('yt-dlp --print playlist_title "%url%" 2^>nul') do set "playlist_title=%%i"

echo.
set /p customName="Use playlist name as folder (enter new name if you need): "
if "!customName!"=="" (
    set "folder_name=!playlist_title!"
) else (
    set "folder_name=!customName!"
)

set "playlistFolder=%DOWNLOAD_PATH%\!folder_name!"
if not exist "!playlistFolder!" mkdir "!playlistFolder!"
cd /d "!playlistFolder!"

echo.
echo Choose playlist format:
echo 1. MP4
echo 2. MP3
echo 0. Back to main menu
set /p pformat="Choose format: "

if "%pformat%"=="0" goto main
if "%pformat%"=="1" (
    yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best" ^
     --merge-output-format mp4 --embed-thumbnail --add-metadata ^
     --ignore-errors --no-overwrites --continue "%url%"
) else if "%pformat%"=="2" (
    yt-dlp -x --audio-format mp3 --audio-quality 0 ^
     --embed-thumbnail --add-metadata ^
     --ignore-errors --no-overwrites --continue "%url%"
) else (
    echo Invalid choice!
)

echo.
echo Press any key to return to main menu...
pause
goto main

:custom_quality
cls
echo ====================================
echo       Custom Quality Download
echo ====================================
echo.
set /p url="Paste YouTube URL (or 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto custom_quality
)

echo.
echo Available formats:
yt-dlp -F "%url%"
echo.
set /p format="Enter format code to download: "

cd /d "%DOWNLOAD_PATH%"
yt-dlp -f "%format%" --merge-output-format mp4 --embed-thumbnail --add-metadata "%url%"

echo.
echo Press any key to return to main menu...
pause
goto main

:batch_download
cls
echo ====================================
echo        Batch URL Download
echo ====================================
echo.
set /p file="Enter path to text file with URLs (one URL per line): "
if not exist "%file%" (
    echo File not found!
    pause
    goto batch_download
)

for /f "usebackq tokens=*" %%i in ("%file%") do (
    echo Downloading %%i
    yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best" ^
     --merge-output-format mp4 --embed-thumbnail --add-metadata "%%i"
)

echo.
echo Press any key to return to main menu...
pause
goto main

:channel_download
cls
echo ====================================
echo       Download Channel Videos
echo ====================================
echo.
set /p url="Enter YouTube Channel URL (or 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto channel_download
)

cd /d "%DOWNLOAD_PATH%"
yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best" ^
 --merge-output-format mp4 --embed-thumbnail --add-metadata ^
 --ignore-errors --continue "%url%"

echo.
echo Press any key to return to main menu...
pause
goto main

:time_segment
cls
echo ==============================================
echo       YOUTUBE VIDEO DOWNLOADER
echo ==============================================
echo.
echo [Download Specific Time Segment]
echo.

set /p url="Enter YouTube URL (or 0 for main menu): "
if "%url%"=="0" goto main
if "%url%"=="" (
    echo No URL provided!
    pause
    goto time_segment
)

:: Ask for start and end times separately
set /p start="Start time (HH:MM:SS): "
set /p end="End time (HH:MM:SS): "

cd /d "%DOWNLOAD_PATH%"
yt-dlp -f "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best" ^
 --merge-output-format mp4 --download-sections "*%start%-%end%" ^
 --embed-thumbnail --add-metadata "%url%"

echo.
echo Segment download completed!
pause
goto main



:open_folder
explorer "%DOWNLOAD_PATH%"
goto main

:exit
echo.
echo Thank you for using YouTube Video Downloader!
echo.
pause
exit

