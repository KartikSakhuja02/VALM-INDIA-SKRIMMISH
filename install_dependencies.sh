#!/bin/bash
# Raspberry Pi-safe dependency installer for VALM India Queue bot

set -e

echo "=================================================="
echo "VALM India Queue - Dependency Installer"
echo "=================================================="
echo ""

# Check if running on Raspberry Pi or Linux
if [[ ! -f /etc/os-release ]]; then
    echo "Warning: This script is designed for Linux/Raspberry Pi"
fi

if [[ -z "${VIRTUAL_ENV:-}" ]]; then
    echo "❌ No active virtual environment detected."
    echo "Activate your venv first, then run this script again."
    echo "Example: source venv/bin/activate"
    exit 1
fi

echo "Step 1: Installing system dependencies (one by one)..."
echo "Updating package lists..."
sudo apt update

echo ""
echo "Installing core runtime packages..."
sudo apt install -y python3-dev build-essential pkg-config || {
    echo "Warning: Failed to install some core runtime packages, continuing..."
}

echo ""
echo "Installing libjpeg-dev..."
sudo apt install -y libjpeg-dev || {
    echo "Warning: Failed to install libjpeg-dev, continuing..."
}

echo ""
echo "Installing zlib1g-dev..."
sudo apt install -y zlib1g-dev || {
    echo "Warning: Failed to install zlib1g-dev, continuing..."
}

echo ""
echo "Installing libpng-dev..."
sudo apt install -y libpng-dev || {
    echo "Warning: Failed to install libpng-dev, continuing..."
}

echo ""
echo "Step 2: Upgrading pip..."
python -m pip install --upgrade pip setuptools wheel

echo ""
echo "Step 3: Downloading binary wheels (no source builds)..."
echo "Using piwheels to avoid heavy local compilation on Raspberry Pi."

mkdir -p wheelhouse

PIP_EXTRA_INDEX_URL="https://www.piwheels.org/simple" \
python -m pip download \
    --prefer-binary \
    --only-binary=:all: \
    --dest wheelhouse \
    -r requirements.txt

echo ""
echo "Step 4: Installing from downloaded wheels..."
PIP_EXTRA_INDEX_URL="https://www.piwheels.org/simple" \
python -m pip install \
    --no-index \
    --find-links=wheelhouse \
    -r requirements.txt

echo ""
echo "Step 5: Verifying key imports..."
python - <<'PY'
import discord
import asyncpg
import dotenv
import google.generativeai
from PIL import Image
print("✅ Dependency imports verified")
PY

echo ""
echo "=================================================="
echo "✅ All dependencies installed successfully!"
echo "=================================================="
echo ""
echo "Saved wheels in: ./wheelhouse"
echo "Next steps:"
echo "1. Configure your .env file with API keys"
echo "2. Run: python bot.py (to test)"
echo "3. Run: sudo systemctl restart valmindiaqueue (if using systemd)"
echo ""
