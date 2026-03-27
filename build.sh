#!/usr/bin/env bash
set -e

APP_NAME="Kinepaper"
APP_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_DIR="$APP_DIR/.venv"
DESKTOP_FILE="$HOME/.local/share/applications/kinepaper.desktop"

echo "== Building $APP_NAME =="

# Python check
if ! command -v python3 >/dev/null 2>&1; then
  echo "ERROR: python3 not found."
  echo "  sudo apt install python3"
  exit 1
fi

# venv module check
if ! python3 -m venv --help >/dev/null 2>&1; then
  echo "ERROR: python3-venv is not installed."
  echo "  sudo apt install python3-venv"
  exit 1
fi

# Create venv, cleaning up on failure
if [ ! -d "$VENV_DIR" ]; then
  echo "Creating virtual environment..."
  if ! python3 -m venv "$VENV_DIR"; then
    rm -rf "$VENV_DIR"
    echo "ERROR: Failed to create virtual environment."
    exit 1
  fi
fi

# Validate venv is intact
if [ ! -f "$VENV_DIR/bin/activate" ]; then
  echo "ERROR: Virtual environment at .venv appears broken (missing activate script)."
  echo "Delete it and re-run this script:"
  echo "  rm -rf '$VENV_DIR'"
  exit 1
fi

# Activate venv
source "$VENV_DIR/bin/activate"

# pip check
if ! command -v pip >/dev/null 2>&1; then
  echo "ERROR: pip is not available in the virtual environment."
  echo "This usually means python3-pip was not installed when the venv was created."
  echo "Fix it by running:"
  echo "  sudo apt install python3-pip"
  echo "  rm -rf '$VENV_DIR'"
  echo "  ./build.sh"
  exit 1
fi

# Install deps
echo "Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt

# Desktop shortcut
echo "Creating desktop shortcut..."
mkdir -p "$(dirname "$DESKTOP_FILE")"

cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=$APP_NAME
Exec=/usr/bin/env bash -c '$APP_DIR/run.sh'
Type=Application
Categories=Utility;
Terminal=false
EOF

chmod +x "$DESKTOP_FILE"

echo "Build complete"
echo "You can now:"
echo "  • Run ./run.sh"
echo "  • Launch '$APP_NAME' from your app menu"