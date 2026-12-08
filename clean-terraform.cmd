@echo off
setlocal
set "ROOT=%~dp0"

echo Searching under "%ROOT%" for .terraform directories and Terraform state files...
set "FOUND="
for /d /r "%ROOT%" %%D in (.terraform) do (
    if exist "%%D\." (
        set "FOUND=1"
        echo %%D
    )
)
for /r "%ROOT%" %%F in (.terraform.locl.hcl) do (
    if exist "%%F" (
        set "FOUND=1"
        echo %%F
    )
)
for /r "%ROOT%" %%F in (terraform.tfstate) do (
    if exist "%%F" (
        set "FOUND=1"
        echo %%F
    )
)
for /r "%ROOT%" %%F in (terraform.tfstate.backup) do (
    if exist "%%F" (
        set "FOUND=1"
        echo %%F
    )
)

if not defined FOUND (
    echo No matching Terraform directories or files found.
    exit /b 0
)

choice /C YN /N /M "Delete all listed directories and files? [Y/N] "
if errorlevel 2 (
    echo Cancelled.
    exit /b 0
)

set "FAILED="
for /r "%ROOT%" %%F in (.terraform.locl.hcl) do (
    if exist "%%F" (
        echo Deleting "%%F"
        del /q "%%F"
        if exist "%%F" set "FAILED=1"
    )
)
for /r "%ROOT%" %%F in (terraform.tfstate) do (
    if exist "%%F" (
        echo Deleting "%%F"
        del /q "%%F"
        if exist "%%F" set "FAILED=1"
    )
)
for /r "%ROOT%" %%F in (terraform.tfstate.backup) do (
    if exist "%%F" (
        echo Deleting "%%F"
        del /q "%%F"
        if exist "%%F" set "FAILED=1"
    )
)
for /d /r "%ROOT%" %%D in (.terraform) do (
    if exist "%%D\." (
        echo Deleting "%%D"
        rd /s /q "%%D"
        if exist "%%D\." set "FAILED=1"
    )
)

if defined FAILED exit /b 1
echo Cleanup complete.
