@echo off
setlocal

set PYTHON_VERSION=3.12
set VENV_DIR=.venv

:: Find Python 3.12
set PYTHON=

for %%c in (python3.12 python3 python) do (
    if not defined PYTHON (
        where %%c >nul 2>&1
        if not errorlevel 1 (
            for /f "tokens=2" %%v in ('%%c --version 2^>^&1') do (
                echo %%v | findstr /b "3.12" >nul
                if not errorlevel 1 (
                    set PYTHON=%%c
                )
            )
        )
    )
)

if not defined PYTHON (
    echo Error: Python %PYTHON_VERSION% not found.
    echo Install it from: https://www.python.org/downloads/release/python-3120/
    echo Make sure to check "Add Python to PATH" during installation.
    exit /b 1
)

for /f "tokens=*" %%v in ('%PYTHON% --version 2^>^&1') do echo Using Python: %PYTHON% ^(%%v^)

:: Create virtual environment
if exist "%VENV_DIR%\" (
    echo Virtual environment '%VENV_DIR%' already exists. Skipping creation.
) else (
    echo Creating virtual environment in '%VENV_DIR%'...
    %PYTHON% -m venv %VENV_DIR%
    echo Virtual environment created.
)

:: Activate and upgrade pip
call "%VENV_DIR%\Scripts\activate.bat"
echo Upgrading pip...
pip install --upgrade pip --quiet

:: Install dependencies if requirements.txt exists
if exist "requirements.txt" (
    echo Installing dependencies from requirements.txt...
    pip install -r requirements.txt
) else (
    echo No requirements.txt found. Skipping dependency installation.
)

echo.
echo Setup complete. Your environment is now active.
echo To activate it later, run:
echo   %VENV_DIR%\Scripts\activate.bat

endlocal
