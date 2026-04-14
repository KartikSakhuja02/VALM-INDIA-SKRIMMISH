#!/bin/bash
# Install a systemd service so the bot runs 24/7 and restarts on crashes/reboots.

set -e

SERVICE_NAME="valmindiaqueue"
CURRENT_USER="${SUDO_USER:-$USER}"
PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
VENV_PYTHON="$PROJECT_DIR/venv/bin/python"
BOT_FILE="$PROJECT_DIR/bot.py"
LOG_DIR="$PROJECT_DIR/logs"
SERVICE_PATH="/etc/systemd/system/${SERVICE_NAME}.service"

if [[ ! -f "$BOT_FILE" ]]; then
    echo "❌ bot.py not found in $PROJECT_DIR"
    exit 1
fi

if [[ ! -x "$VENV_PYTHON" ]]; then
    echo "❌ venv python not found at $VENV_PYTHON"
    echo "Create venv and install deps first."
    exit 1
fi

mkdir -p "$LOG_DIR"

echo "=================================================="
echo "Installing systemd service: ${SERVICE_NAME}"
echo "=================================================="
echo "User: $CURRENT_USER"
echo "Project: $PROJECT_DIR"
echo ""

sudo bash -c "cat > '$SERVICE_PATH' <<EOF
[Unit]
Description=VALM India Queue Discord Bot
After=network-online.target postgresql.service
Wants=network-online.target

[Service]
Type=simple
User=$CURRENT_USER
WorkingDirectory=$PROJECT_DIR
ExecStart=$VENV_PYTHON $BOT_FILE
Restart=always
RestartSec=5
Environment=PYTHONUNBUFFERED=1

StandardOutput=append:$LOG_DIR/bot.log
StandardError=append:$LOG_DIR/bot.error.log

[Install]
WantedBy=multi-user.target
EOF"

sudo systemctl daemon-reload
sudo systemctl enable "$SERVICE_NAME"
sudo systemctl restart "$SERVICE_NAME"

echo ""
echo "=================================================="
echo "✅ Service installed and started"
echo "=================================================="
echo "Check status: sudo systemctl status $SERVICE_NAME"
echo "Follow logs:  tail -f $LOG_DIR/bot.log"
echo "Errors:       tail -f $LOG_DIR/bot.error.log"
echo ""