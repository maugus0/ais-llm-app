#!/bin/bash

set -e

PYTHON_VERSION="3.12"
VENV_DIR=".venv"

# Find Python 3.12
find_python() {
    for cmd in python3.12 python3 python; do
        if command -v "$cmd" &>/dev/null; then
            version=$("$cmd" --version 2>&1 | grep -oE '[0-9]+\.[0-9]+')
            if [[ "$version" == "$PYTHON_VERSION" ]]; then
                echo "$cmd"
                return 0
            fi
        fi
    done
    return 1
}

PYTHON=$(find_python) || {
    echo "Error: Python $PYTHON_VERSION not found."
    echo "Install it via:"
    echo "  brew install python@3.12   (macOS)"
    echo "  sudo apt install python3.12  (Ubuntu/Debian)"
    exit 1
}

echo "Using Python: $PYTHON ($($PYTHON --version))"

# Create virtual environment
if [ -d "$VENV_DIR" ]; then
    echo "Virtual environment '$VENV_DIR' already exists. Skipping creation."
else
    echo "Creating virtual environment in '$VENV_DIR'..."
    "$PYTHON" -m venv "$VENV_DIR"
    echo "Virtual environment created."
fi

# Activate and upgrade pip
source "$VENV_DIR/bin/activate"
echo "Upgrading pip..."
pip install --upgrade pip --quiet

# Install dependencies if requirements.txt exists
if [ -f "requirements.txt" ]; then
    echo "Installing dependencies from requirements.txt..."
    pip install -r requirements.txt
else
    echo "No requirements.txt found. Skipping dependency installation."
fi

echo ""
echo "Setup complete. Activate your environment with:"
echo "  source $VENV_DIR/bin/activate"
