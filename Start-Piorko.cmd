@echo off
setlocal EnableExtensions DisableDelayedExpansion
cd /d "%~dp0" || exit /b 1
set "VB=%ProgramFiles%\Oracle\VirtualBox\VBoxManage.exe"
if defined VBOX_MSI_INSTALL_PATH set "VB=%VBOX_MSI_INSTALL_PATH%\VBoxManage.exe"
if not exist "%VB%" (
  echo Zainstaluj Oracle VirtualBox 7 z https://www.virtualbox.org/
  pause
  exit /b 1
)
set "VM=Piorko-0.1.5-Live"
set "ISO=%CD%\out\piorko-0.1.5-amd64.iso"
set "DIAG=%CD%\debug\narzedzia.iso"
if not exist "%DIAG%" goto missing
if not exist "%ISO%" goto missing
echo Sprawdzam SHA-256 obrazu Piorko Linux...
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $expected=((Get-Content -LiteralPath ($env:ISO+'.sha256') -TotalCount 1) -split '\s+')[0]; if ((Get-FileHash -LiteralPath $env:ISO -Algorithm SHA256).Hash -ne $expected) { exit 1 }"
if errorlevel 1 (
  echo Nie udalo sie zweryfikowac ISO. Sprawdz plik .sha256 i pobranie.
  pause
  exit /b 1
)
"%VB%" showvminfo "%VM%" >nul 2>&1
if not errorlevel 1 (
  echo Maszyna %VM% juz istnieje. Uruchom ja w VirtualBox.
  pause
  exit /b 0
)
if not exist "build" mkdir "build"
if not exist "build" goto fail
echo Tworze maszyne Live bez dysku. Plik portu COM1 to build\serial.log.
"%VB%" createvm --name "%VM%" --ostype Debian_64 --register || goto fail
"%VB%" modifyvm "%VM%" --memory 4096 --cpus 2 --ioapic on --graphicscontroller vmsvga --vram 128 --boot1 dvd --boot2 none --boot3 none --boot4 none --nic1 nat || goto fail
"%VB%" storagectl "%VM%" --name SATA --add sata --controller IntelAhci --portcount 3 || goto fail
"%VB%" storageattach "%VM%" --storagectl SATA --port 0 --device 0 --type dvddrive --medium "%ISO%" || goto fail
"%VB%" storageattach "%VM%" --storagectl SATA --port 1 --device 0 --type dvddrive --medium "%DIAG%" || goto fail
"%VB%" modifyvm "%VM%" --uart1 0x3F8 4 --uartmode1 file "%CD%\build\serial.log" || goto fail
"%VB%" startvm "%VM%" --type gui || goto fail
exit /b 0
:missing
echo Brak obrazu ISO. Rozpakuj pelne archiwum i sprawdz pliki w out oraz debug.
pause
exit /b 1
:fail
echo Sprawdz blad powyzej i konfiguracje maszyny w VirtualBox.
echo Istniejace maszyny nie beda automatycznie usuwane ani zmieniane.
pause
exit /b 1
