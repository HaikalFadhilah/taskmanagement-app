#!/bin/bash
# Regenerate FlowTask.figcraft from build.py
set -e
cd "$(dirname "$0")"
P="C:/Users/oscxk/OneDrive/Documents/MYPROJECT/taskmanagement_app"
CLI="C:/Users/oscxk/FigCraft/app/figcraft-0.19.0-windows-x64-portable/figcraft-cli.exe"
python build.py build.json
"$CLI" run build.json --out "$P/FlowTask.figcraft" --automation-read-root "$P" --automation-write-root "$P" | grep -v '"ok":true' || true
