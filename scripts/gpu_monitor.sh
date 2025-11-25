#!/bin/bash

# Real-time GPU monitoring for M2
# Shows GPU usage, memory, and power

echo "🎮 M2 GPU Monitor (Press Ctrl+C to stop)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if asitop is installed
if command -v asitop &> /dev/null; then
    echo "Using asitop for detailed GPU stats..."
    sudo asitop
elif command -v powermetrics &> /dev/null; then
    echo "Using powermetrics (requires sudo)..."
    sudo powermetrics --samplers gpu_power,cpu_power --show-initial-usage -i 1000
else
    echo "⚠️  Install asitop for better monitoring:"
    echo "    pip3 install asitop"
    echo ""
    echo "Basic stats:"
    while true; do
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        echo "$(date '+%H:%M:%S')"
        vm_stat | grep -E "Pages (active|wired|free):"
        ps aux | head -1
        ps aux | grep -E "(ollama|lmstudio|python)" | grep -v grep | head -5
        sleep 2
        clear
    done
fi
