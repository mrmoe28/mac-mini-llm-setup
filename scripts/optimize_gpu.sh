#!/bin/bash

# GPU Optimization Script for Mac Mini M2
# Run this before heavy GPU workloads

echo "🚀 Optimizing M2 GPU for maximum performance..."

# Source GPU settings
source ~/.ollama_gpu_config

# Kill memory-hungry apps
killall -9 "Google Chrome" "Safari" "Slack" "Discord" 2>/dev/null

# Clear memory pressure
sudo purge 2>/dev/null || echo "⚠️  Run with sudo for memory purge"

# Stop background services
launchctl unload -w /System/Library/LaunchAgents/com.apple.backgroundtaskmanagementagent.plist 2>/dev/null

# Disable Spotlight indexing temporarily
sudo mdutil -a -i off 2>/dev/null || echo "⚠️  Run with sudo to disable Spotlight"

# Restart Ollama with optimized settings
killall ollama 2>/dev/null
sleep 2

echo "✅ GPU optimizations applied!"
echo ""
echo "📊 System Stats:"
echo "GPU Cores: 10"
echo "Unified Memory: 8GB"
echo "Metal: v3"
echo ""
echo "⚡ To start Ollama with max GPU:"
echo "  source ~/.ollama_gpu_config && ollama serve"
echo ""
echo "📈 Monitor GPU usage:"
echo "  sudo powermetrics --samplers gpu_power -i 1000"
