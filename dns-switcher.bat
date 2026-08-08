@echo off
:: Automatically request Administrative privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo Requesting administrative privileges...
    powershell -Command "Start-Process '%~f0' -Verb RunAs"
    exit /b
)
title DNS Switcher v1.0
setlocal enabledelayedexpansion

:: Define ANSI Colors
for /f "tokens=1,2 delims=#" %%a in ('"prompt $H#$E# & echo on & for %%b in (1) do rem"') do set "ESC=%%b"

set "C_RESET=%ESC%[0m"
set "C_CYAN=%ESC%[96m"
set "C_GREEN=%ESC%[92m"
set "C_YELLOW=%ESC%[93m"
set "C_BLUE=%ESC%[94m"
set "C_RED=%ESC%[91m"
set "C_GRAY=%ESC%[90m"
set "C_WHITE=%ESC%[97m"
set "C_BOLD=%ESC%[1m"

:: Parse DNS items dynamically from the DATA section below
set dns_count=0
for /f "tokens=1,2,3 delims=|" %%a in ('findstr /b "DATA:" "%~f0"') do (
    set "line=%%a"
    set "line=!line:DATA:=!"
    set /a dns_count+=1
    set "dns_name[!dns_count!]=!line!"
    set "dns_p[!dns_count!]=%%b"
    set "dns_s[!dns_count!]=%%c"
)

goto menu

:: Function to show fixed Header
:draw_header
cls
echo %C_CYAN%============================================================%C_RESET%
echo %C_BOLD%%C_WHITE%                       DNS Switcher v1.0%C_RESET%
echo %C_CYAN%============================================================%C_RESET%
echo.
exit /b

:: ============================================================

:menu
call :draw_header
echo %C_YELLOW%Available Network Adapters:%C_RESET%
echo %C_GRAY%--------------------------------------------%C_RESET%
set net_count=0

for /f "tokens=*" %%a in ('powershell -NoProfile -Command "Get-NetAdapter | Select-Object -ExpandProperty Name"') do (
    set /a net_count+=1
    set "ifname!net_count!=%%a"
    
    :: Get IP Address
    set "ip_status=None / Disconnected"
    for /f "tokens=2 delims=:" %%x in ('netsh interface ipv4 show address "%%a" 2^>nul ^| find "IP Address"') do (
        set "ip_str=%%x"
        for /f "tokens=*" %%z in ("!ip_str!") do set "ip_status=%%z"
    )

    :: Get DNS status
    set "dns_mode=Unknown"
    set "dns_list="
    
    for /f "tokens=2 delims=:" %%x in ('netsh interface ipv4 show dnsservers "%%a" 2^>nul ^| find "Statically Configured"') do (
        set "dns_mode=Static"
    )

    if "!dns_mode!"=="Static" (
        for /f "tokens=*" %%x in ('netsh interface ipv4 show dnsservers "%%a" 2^>nul') do (
            set "d_line=%%x"
            echo !d_line! | find "." >nul
            if not errorlevel 1 (
                for %%d in (!d_line!) do (
                    echo %%d | find "." >nul
                    if not errorlevel 1 (
                        if "!dns_list!"=="" (
                            set "dns_list=%%d"
                        ) else (
                            echo !dns_list! | find "%%d" >nul
                            if errorlevel 1 set "dns_list=!dns_list! - %%d"
                        )
                    )
                )
            )
        )
    )
    if "!dns_list!"=="" set "dns_list=None / Automatic (DHCP)"

    echo    %C_GREEN%!net_count!.%C_RESET% %C_BOLD%%C_WHITE%%%a%C_RESET%
    echo        %C_GRAY%IPv4:%C_RESET% %C_CYAN%!ip_status!%C_RESET%
    echo        %C_GRAY%DNS:%C_RESET%  %C_CYAN%!dns_list!%C_RESET%
    echo.
)

if %net_count%==0 (
    echo %C_RED%No network adapters found!%C_RESET%
    pause
    goto exit
)

echo %C_GRAY%--------------------------------------------%C_RESET%
echo    %C_RED%0. Exit%C_RESET%
echo.
set "net_choice="
set /p net_choice="%C_YELLOW%Select adapter number:%C_RESET% "

if "%net_choice%"=="0" goto exit
if "%net_choice%"=="" goto invalid_adapter

:: Validate adapter selection
set "selected_net="
for /l %%i in (1,1,%net_count%) do (
    if "%net_choice%"=="%%i" set "selected_net=!ifname%%i!"
)

if "!selected_net!"=="" (
    :invalid_adapter
    echo.
    echo %C_RED%Invalid adapter option! Please try again.%C_RESET%
    timeout /t 2 >nul
    goto menu
)

:select_dns
call :draw_header
:: Fetch current settings for selected adapter
set "sel_ip=None / Disconnected"
for /f "tokens=2 delims=:" %%x in ('netsh interface ipv4 show address "%selected_net%" 2^>nul ^| find "IP Address"') do (
    set "ip_str=%%x"
    for /f "tokens=*" %%z in ("!ip_str!") do set "sel_ip=%%z"
)

set "sel_dns_mode="
set "sel_dns_final="
for /f "tokens=2 delims=:" %%x in ('netsh interface ipv4 show dnsservers "%selected_net%" 2^>nul ^| find "Statically Configured"') do (
    set "sel_dns_mode=Static"
)

if "%sel_dns_mode%"=="Static" (
    for /f "tokens=*" %%x in ('netsh interface ipv4 show dnsservers "%selected_net%" 2^>nul') do (
        set "d_line=%%x"
        echo !d_line! | find "." >nul
        if not errorlevel 1 (
            for %%d in (!d_line!) do (
                echo %%d | find "." >nul
                if not errorlevel 1 (
                    if "!sel_dns_final!"=="" (
                        set "sel_dns_final=%%d"
                    ) else (
                        echo !sel_dns_final! | find "%%d" >nul
                        if errorlevel 1 set "sel_dns_final=!sel_dns_final! - %%d"
                    )
                )
            )
        )
    )
)
if "!sel_dns_final!"=="" set "sel_dns_final=None / Automatic (DHCP)"

echo %C_YELLOW%Selected Adapter:%C_RESET% %C_BOLD%%C_WHITE%%selected_net%%C_RESET%
echo    %C_GRAY%IPv4:%C_RESET% %C_CYAN%%sel_ip%%C_RESET%
echo    %C_GRAY%DNS:%C_RESET%  %C_CYAN%%sel_dns_final%%C_RESET%
echo.
echo %C_YELLOW%Select DNS Server:%C_RESET%
echo %C_GRAY%--------------------------------------------%C_RESET%

:: Dynamic DNS Menu Generation
for /l %%i in (1,1,%dns_count%) do (
    if "!dns_p[%%i]!"=="DHCP" (
        echo    %C_GREEN%%%i.%C_RESET% %C_WHITE%!dns_name[%%i]!%C_RESET%
    ) else (
        if "!dns_s[%%i]!"=="" (
            echo    %C_GREEN%%%i.%C_RESET% %C_WHITE%!dns_name[%%i]!%C_RESET% %C_GRAY%^(!dns_p[%%i]!^)%C_RESET%
        ) else (
            echo    %C_GREEN%%%i.%C_RESET% %C_WHITE%!dns_name[%%i]!%C_RESET% %C_GRAY%^(!dns_p[%%i]!, !dns_s[%%i]!^)%C_RESET%
        )
    )
)
echo.
echo    %C_RED%0. Back to Adapter Selection%C_RESET%
echo.
set "dns_choice="
set /p dns_choice="%C_YELLOW%Select DNS number (0-%dns_count%):%C_RESET% "

if "%dns_choice%"=="0" goto menu
if "%dns_choice%"=="" goto invalid_dns

:: Validate DNS selection
set "valid_dns=0"
for /l %%i in (1,1,%dns_count%) do (
    if "%dns_choice%"=="%%i" set valid_dns=1
)

if %valid_dns%==1 (
    goto apply_dns
)

:invalid_dns
echo.
echo %C_RED%Invalid DNS option! Please try again.%C_RESET%
timeout /t 2 >nul
goto select_dns

:apply_dns
echo.
set "target_name=!dns_name[%dns_choice%]!"
set "primary=!dns_p[%dns_choice%]!"
set "secondary=!dns_s[%dns_choice%]!"

if "!primary!"=="DHCP" (
    echo %C_YELLOW%Restoring DHCP ^(Automatic DNS^) for "%selected_net%"...%C_RESET%
    netsh interface ipv4 set dns name="%selected_net%" source=dhcp >nul 2>&1
) else (
    echo %C_YELLOW%Setting !target_name! for "%selected_net%"...%C_RESET%
    netsh interface ipv4 set dnsservers name="%selected_net%" static !primary! primary >nul 2>&1
    if not "!secondary!"=="" (
        netsh interface ipv4 add dnsservers name="%selected_net%" !secondary! index=2 >nul 2>&1
    )
)

if errorlevel 1 (
    echo.
    echo %C_RED%ERROR: Failed to apply DNS settings!%C_RESET% 
    echo %C_RED%Please make sure the script is running with Administrator privileges.%C_RESET%
) else (
    echo.
    echo %C_GREEN%SUCCESS: !target_name! configured successfully for "%selected_net%".%C_RESET%
)

echo.
pause
goto menu

:exit
echo.
echo %C_GRAY%Exiting DNS Switcher...%C_RESET%
timeout /t 1 >nul
exit

:: ============================================================
::                 DNS LIST DATA SECTION
:: ============================================================
:: Add, remove, or change order here directly!
:: Format: DATA:Name|Primary IP|Secondary IP
:: ============================================================
DATA:DHCP (Automatic - Restore default)|DHCP|
DATA:Google DNS|8.8.8.8|8.8.4.4
DATA:Cloudflare DNS|1.1.1.1|1.0.0.1
DATA:Shecan DNS|185.51.200.2|178.22.122.100
DATA:403 DNS|10.202.10.202|10.202.10.102
DATA:Electrotm DNS|78.157.42.100|78.157.42.101
DATA:Radar DNS|10.202.10.1|10.202.10.2
DATA:OpenDNS|208.67.222.222|208.67.220.220
DATA:My New DNS|1.2.3.4|5.6.7.8