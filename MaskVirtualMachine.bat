@echo off
setlocal enabledelayedexpansion
title LockDownBrowserBypass

cls
echo ============================================================
echo   LockDownBrowserBypass
echo ============================================================
echo.
echo  BEFORE YOU CONTINUE, MAKE SURE:
echo.
echo   1. You already have a VM set up in VirtualBox
echo.
echo   2. You already have an OS installed in the vm (Preferably Windows 10) (ISO not provided.)
echo.
echo   3. The firmware of the virtual machine is set to BIOS (not EFI)
echo.
echo   4. All virtual machines currently open in VirtualBox are currently shut down and closed, and the VirtualBox Dashboard is closed (If any are open)
echo.
echo   5. Make sure the disk controller on the vm is set to AHCI.
echo.
echo   6. Competely remove the CD Drive (after you already installed the OS.)
echo.
echo ============================================================
echo.
pause
echo.

REM --- Locate VBoxManage ---
set "DEFAULTDIR=C:\Program Files\Oracle\VirtualBox"
set "VBOXDIR="
set /p VBOXDIR="Enter your VirtualBox install directory (press Enter for default) Ex: C:\Program Files\Oracle\VirtualBox: "

if "%VBOXDIR%"=="" set "VBOXDIR=%DEFAULTDIR%"

if not exist "%VBOXDIR%\VBoxManage.exe" (
    echo.
    echo [ERROR] VBoxManage.exe was not found at:
    echo         %VBOXDIR%
    echo.
    echo  Check that this is the correct VirtualBox install directory and try again.
    echo.
    pause
    exit /b 1
)
cd /d "%VBOXDIR%"

:GETNAME
set "VMNAME="
set /p VMNAME="Enter your VM name exactly as it appears in VirtualBox: "

if "%VMNAME%"=="" (
    echo.
    echo [ERROR] VM name cannot be blank.
    echo.
    goto GETNAME
)

echo.
echo You entered: "%VMNAME%"
set /p CONFIRM="Is this correct? (Y/N): "
if /i not "%CONFIRM%"=="Y" (
    echo.
    goto GETNAME
)

REM --- Confirm the VM actually exists ---
echo.
echo Checking that "%VMNAME%" exists in VirtualBox ...
VBoxManage showvminfo "%VMNAME%" >nul 2>nul
if errorlevel 1 (
    echo.
    echo [ERROR] No VM named "%VMNAME%" was found.
    echo         Check the exact spelling/capitalization in VirtualBox Manager
    echo         and try again.
    echo.
    goto GETNAME
)

REM --- Confirm the VM is powered off ---
for /f "tokens=2 delims=:" %%s in ('VBoxManage showvminfo "%VMNAME%" ^| findstr /b "State:"') do set "VMSTATE=%%s"
echo !VMSTATE! | findstr /i "powered off aborted saved" >nul
if errorlevel 1 (
    echo.
    echo [ERROR] "%VMNAME%" does not appear to be powered off.
    echo         Current state:!VMSTATE!
    echo         Shut the VM down completely in VirtualBox, then run this script again.
    echo.
    pause
    exit /b 1
)

:GETACTION
echo.
echo ============================================================
echo   What do you want to do to "%VMNAME%"?
echo ============================================================
echo.
echo   [1] Patch  - apply the hardening settings
echo   [2] Undo   - revert the hardening settings
echo.
set "ACTION="
set /p ACTION="Enter 1 or 2: "

if "%ACTION%"=="1" goto PATCH
if "%ACTION%"=="2" goto UNDO

echo.
echo [ERROR] Please enter 1 or 2.
goto GETACTION

:PATCH
echo.
echo ============================================================
echo   Applying settings to "%VMNAME%" ...
echo ============================================================
echo.

set ERRORCOUNT=0

call :RUN VBoxManage modifyvm "%VMNAME%" --paravirtprovider none
call :RUN VBoxManage modifyvm "%VMNAME%" --cpus 4 --memory 8192 --vram 128
call :RUN VBoxManage modifyvm "%VMNAME%" --nictype1 82540EM --macaddress1 001A2B3C4D5E
call :RUN VBoxManage modifyvm "%VMNAME%" --clipboard-mode disabled --draganddrop disabled

call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVendor" "American Megatrends Inc."
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVersion" "2.17.1246"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSReleaseDate" "03/12/21"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVendor" "Dell Inc."
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemProduct" "OptiPlex 7090"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVersion" "1.0"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemSerial" "7H4K2N3"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardVendor" "Dell Inc."
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardProduct" "0K3CM7"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardSerial" "/7H4K2N3/CN1234567890/"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiChassisVendor" "Dell Inc."
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/acpi/0/Config/AcpiOemId" "DELL  "
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/acpi/0/Config/AcpiCreatorId" "ASL "
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/CPUM/HVPEnable" 0
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/ModelNumber" "Samsung SSD 860 EVO 500GB"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/SerialNumber" "S3Z9NB0K123456A"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/FirmwareRevision" "RVT04B6Q"

echo.
echo ------------------------------------------------------------
echo   Applied settings (verify below):
echo ------------------------------------------------------------
VBoxManage getextradata "%VMNAME%" enumerate

goto SUMMARY

:UNDO
echo.
echo ============================================================
echo   Reverting settings on "%VMNAME%" ...
echo ============================================================
echo.

set ERRORCOUNT=0

call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVendor"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSVersion"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBIOSReleaseDate"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVendor"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemProduct"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemVersion"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiSystemSerial"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardVendor"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardProduct"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiBoardSerial"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/pcbios/0/Config/DmiChassisVendor"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/acpi/0/Config/AcpiOemId"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/acpi/0/Config/AcpiCreatorId"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/CPUM/HVPEnable"
call :RUN VBoxManage modifyvm "%VMNAME%" --paravirtprovider default
call :RUN VBoxManage modifyvm "%VMNAME%" --nictype1 82540EM --macaddress1 auto
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/ModelNumber"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/SerialNumber"
call :RUN VBoxManage setextradata "%VMNAME%" "VBoxInternal/Devices/ahci/0/Config/Port0/FirmwareRevision"

echo.
echo ------------------------------------------------------------
echo   Remaining settings (should show no VBoxInternal entries):
echo ------------------------------------------------------------
VBoxManage getextradata "%VMNAME%" enumerate

goto SUMMARY

:SUMMARY
echo.
echo ============================================================
if %ERRORCOUNT%==0 (
    echo   ALL COMMANDS COMPLETED SUCCESSFULLY
) else (
    echo   FINISHED WITH %ERRORCOUNT% ERROR^(S^) - see above for which lines failed
)
echo ============================================================

if "%ACTION%"=="1" goto SHOWPATCHNOTES
goto SKIPNOTES

:SHOWPATCHNOTES
echo.
echo   AFTER THIS FINISHES, DO THIS:
echo.
echo   1. DO NOT install Guest Additions into the virtual machine, as the browser could find that it is installed or running in the background of the virtual machine and instantly block it.
echo.
echo   2. You do not need to run this script again, you will just start the virtual machine like normal every time and it will already be patched.
echo.
echo   3. After you close this window, start your VirtualBox VM and install LockDown Browser and start your test as you would on a normal computer (LockDown Browser install not provided)
echo.
echo   4. I am NOT responsible if you get your exam flagged because the browser found something in the middle of your test, use this at your own risk!
echo.
echo   5. This script currently only works with LockDown Browser, not Safe Exam Browser. It might work with others, but that has been untested.
echo.
echo   6. Make sure the network adapter is set to "Bridged" in the vm.
echo.
echo   7. If your exam includes Monitor, you can chain your webcam/mic to the virtual machine using the "Devices" section at the top and then going to "Webcams" and checking which ever one is your webcam. You may also need to go to the "USB" section in the devices menu and select your webcam/mic if you use a seperate microphone/headset.
echo.
echo   8. You can press Right CTRL+F to fullscreen the Virtual Machine.
echo.
echo   9. Make sure that you at least try to set the display resolution in the VM to the highest you can so it fits most of your monitor (Wont work as well since Guest Additions arent installed.)
echo.
echo   10. If you ever want to undo these patches for any reason, you can rerun this script again and enter "2" when prompted to select an option.
echo.
echo   11. Its also best to make sure the username for the user account in VirtualBox is an actual name, not just "Vbox", or any name that can look like a virtual machine, as the browser could find that and possibly block it.
echo.
echo   12. Make sure the ram is actually a reasonable amount (like 2048 or 8192) and the disk size is like 80 GB and that the CPU has 4 cores (depending on your CPU model) as the browser could block this.
echo.
echo ============================================================

:SKIPNOTES
echo.
echo Press Enter to close this window.
pause >nul
exit /b 0

echo.
echo Press Enter to close this window.
pause >nul
exit /b 0
:RUN
echo Running: %*
%*
if errorlevel 1 (
    echo   [FAILED] Exit code %errorlevel% - command above did not complete successfully.
    set /a ERRORCOUNT+=1
) else (
    echo   [OK]
)
echo.
goto :eof
