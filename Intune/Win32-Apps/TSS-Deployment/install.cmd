@echo off
setlocal

set "MS_DATA=C:\MS_DATA"
set "TSS_ROOT=%MS_DATA%\TSS"
set "SRC=%~dp0"

REM 1) Ensure C:\MS_DATA exists
if not exist "%MS_DATA%" (
    mkdir "%MS_DATA%"
)

REM 2) Check if TSS folder exists in source directory
if not exist "%SRC%TSS" (
    echo TSS folder not found in package source "%SRC%". >&2
    exit /b 1
)

REM 3) Remove existing TSS installation if present (for clean install/update)
if exist "%TSS_ROOT%" (
    echo Removing existing TSS installation...
    rd /s /q "%TSS_ROOT%"
    if errorlevel 1 (
        echo Warning: Failed to remove existing %TSS_ROOT%, continuing anyway...
    )
)

REM 4) Copy TSS folder from source to C:\MS_DATA\TSS
echo Copying TSS folder from %SRC%TSS to %TSS_ROOT%...
xcopy "%SRC%TSS" "%TSS_ROOT%" /E /I /Y /Q
if errorlevel 1 (
    echo Failed to copy TSS folder to %TSS_ROOT%. >&2
    exit /b 1
)

REM 5) Verify TSS.ps1 exists after copy
if not exist "%TSS_ROOT%\TSS.ps1" (
    echo TSS.ps1 not found after copy. Installation may have failed. >&2
    exit /b 1
)

echo TSS installation completed successfully.
exit /b 0
