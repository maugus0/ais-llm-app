#!/usr/bin/env bash
# Run the Flask app using the venv's Python (no need to activate first)
cd "$(dirname "$0")"
if [[ ! -d venv ]]; then
  echo "Creating venv and installing dependencies..."
  python3 -m venv venv
  venv/bin/pip install -r requirements.txt
fi
exec venv/bin/python app.py
