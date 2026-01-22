#!/bin/bash
# Setup script for Charm.li Manual Optimizer

set -e

echo "=== Charm.li Manual Optimizer Setup ==="
echo

# Detect OS
if [[ "$OSTYPE" == "darwin"* ]]; then
    PKG_MANAGER="brew"
    echo "Detected: macOS"
elif [[ -f /etc/debian_version ]]; then
    PKG_MANAGER="apt"
    echo "Detected: Debian/Ubuntu"
elif [[ -f /etc/redhat-release ]]; then
    PKG_MANAGER="dnf"
    echo "Detected: RHEL/Fedora"
else
    PKG_MANAGER="unknown"
    echo "Warning: Unknown OS, manual installation may be required"
fi

echo

# Install system dependencies
echo "=== Installing system dependencies ==="

if [[ "$PKG_MANAGER" == "brew" ]]; then
    # macOS with Homebrew
    brew install jbig2enc jpeg-xl webp
elif [[ "$PKG_MANAGER" == "apt" ]]; then
    # Debian/Ubuntu
    sudo apt update
    sudo apt install -y jbig2enc libjxl-tools webp
elif [[ "$PKG_MANAGER" == "dnf" ]]; then
    # Fedora/RHEL
    sudo dnf install -y jbig2enc libjxl-tools libwebp-tools
else
    echo "Please install manually:"
    echo "  - jbig2enc (JBIG2 encoder)"
    echo "  - libjxl-tools (JPEG XL encoder: cjxl)"
    echo "  - webp (WebP tools, fallback)"
fi

echo

# Create virtual environment
echo "=== Setting up Python environment ==="

if ! command -v python3 &> /dev/null; then
    echo "Error: Python 3 not found. Please install Python 3.9+"
    exit 1
fi

python3 -m venv venv
source venv/bin/activate

pip install --upgrade pip
pip install -r requirements.txt

echo
echo "=== Setup complete! ==="
echo
echo "Usage:"
echo "  source venv/bin/activate"
echo "  python optimize.py /path/to/charm_data ./output"
echo
echo "Options:"
echo "  --dpi 150        Render DPI (default: 150)"
echo "  --quality 80     JPEG XL quality (default: 80)"
echo "  --lossless       Use lossless JBIG2 (larger files)"
echo
