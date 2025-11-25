#!/bin/bash

# Connect to Mini PC LLM Server
# Run this to test connection and configure your Mac Mini as client

echo "🔌 LLM Server Connection Setup"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Step 1: Get Mini PC IP
read -p "Enter your Mini PC IP address (e.g., 192.168.1.100): " MINIPC_IP

if [ -z "$MINIPC_IP" ]; then
    echo "❌ IP address required!"
    exit 1
fi

# Step 2: Choose server type
echo ""
echo "Which LLM server is running on Mini PC?"
echo "  1) LM Studio (port 1234)"
echo "  2) Ollama (port 11434)"
read -p "Choose (1 or 2): " SERVER_TYPE

if [ "$SERVER_TYPE" = "1" ]; then
    PORT=1234
    SERVER_URL="http://$MINIPC_IP:$PORT"
    echo "✓ Using LM Studio server"
elif [ "$SERVER_TYPE" = "2" ]; then
    PORT=11434
    SERVER_URL="http://$MINIPC_IP:$PORT"
    echo "✓ Using Ollama server"
else
    echo "❌ Invalid choice!"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "🧪 Testing connection to $SERVER_URL..."
echo ""

# Test connection
if curl -s --max-time 5 "$SERVER_URL/v1/models" > /dev/null 2>&1 || \
   curl -s --max-time 5 "$SERVER_URL/api/tags" > /dev/null 2>&1; then
    echo "✅ Connection successful!"
    echo ""

    # Save configuration
    cat > ~/.llm_server_config << EOF
# LLM Server Configuration
export LLM_SERVER_IP="$MINIPC_IP"
export LLM_SERVER_PORT="$PORT"
export LLM_SERVER_URL="$SERVER_URL"
export OLLAMA_HOST="$MINIPC_IP:$PORT"
EOF

    # Add to shell profile
    if ! grep -q "llm_server_config" ~/.zshrc; then
        echo "" >> ~/.zshrc
        echo "# LLM Server Connection" >> ~/.zshrc
        echo "source ~/.llm_server_config" >> ~/.zshrc
    fi

    source ~/.llm_server_config

    echo "✓ Configuration saved to ~/.llm_server_config"
    echo "✓ Auto-load enabled in ~/.zshrc"
    echo ""

    # Show available models
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "📦 Available models on server:"
    echo ""

    if [ "$SERVER_TYPE" = "1" ]; then
        curl -s "$SERVER_URL/v1/models" | python3 -c "import sys,json; models=json.load(sys.stdin).get('data',[]); print('\\n'.join([f\"  - {m.get('id','')}\" for m in models]))" 2>/dev/null || echo "  (Run 'curl $SERVER_URL/v1/models' to see models)"
    else
        curl -s "$SERVER_URL/api/tags" | python3 -c "import sys,json; models=json.load(sys.stdin).get('models',[]); print('\\n'.join([f\"  - {m.get('name','')} ({m.get('size',0)/1e9:.1f}GB)\" for m in models]))" 2>/dev/null || echo "  (Run 'curl $SERVER_URL/api/tags' to see models)"
    fi

    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "✅ Setup complete!"
    echo ""
    echo "📝 Next steps:"
    echo "  1. Test chat: ./chat-with-server.sh"
    echo "  2. Configure VS Code: cat ~/LLM_SERVER_ARCHITECTURE.md"
    echo "  3. Use in code: source ~/.llm_server_config"
    echo ""
    echo "🔧 Environment variables set:"
    echo "  LLM_SERVER_URL=$LLM_SERVER_URL"
    echo "  OLLAMA_HOST=$OLLAMA_HOST"

else
    echo "❌ Connection failed!"
    echo ""
    echo "Troubleshooting:"
    echo "  1. Is Mini PC on and connected to network?"
    echo "  2. Is LM Studio/Ollama running on Mini PC?"
    echo "  3. Is firewall blocking port $PORT?"
    echo "  4. Try: ping $MINIPC_IP"
    echo ""
    echo "On Mini PC, run:"
    if [ "$SERVER_TYPE" = "1" ]; then
        echo "  - Open LM Studio → Local Server → Start Server"
    else
        echo "  - OLLAMA_HOST=0.0.0.0:11434 ollama serve"
    fi
    exit 1
fi
