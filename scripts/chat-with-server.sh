#!/bin/bash

# Interactive Chat with Remote LLM Server
# Uses Mini PC for processing, Mac Mini just displays

# Load server config
if [ -f ~/.llm_server_config ]; then
    source ~/.llm_server_config
else
    echo "❌ Server not configured. Run: ./connect-to-llm-server.sh"
    exit 1
fi

# Choose model
echo "🤖 Remote LLM Chat"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Server: $LLM_SERVER_URL"
echo ""

# Detect server type and get models
if curl -s --max-time 3 "$LLM_SERVER_URL/v1/models" > /dev/null 2>&1; then
    # LM Studio
    SERVER_TYPE="lmstudio"
    echo "Available models:"
    curl -s "$LLM_SERVER_URL/v1/models" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('data', [])
for i, m in enumerate(models, 1):
    print(f'  {i}) {m.get(\"id\", \"unknown\")}')
" || echo "  (Unable to fetch models)"

elif curl -s --max-time 3 "$LLM_SERVER_URL/api/tags" > /dev/null 2>&1; then
    # Ollama
    SERVER_TYPE="ollama"
    echo "Available models:"
    curl -s "$LLM_SERVER_URL/api/tags" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('models', [])
for i, m in enumerate(models, 1):
    size = m.get('size', 0) / 1e9
    print(f'  {i}) {m.get(\"name\", \"unknown\")} ({size:.1f}GB)')
" || echo "  (Unable to fetch models)"
else
    echo "❌ Cannot connect to server!"
    echo "Is the server running on Mini PC?"
    exit 1
fi

echo ""
read -p "Choose model number (or press Enter for default): " MODEL_NUM

# Get model name based on choice
if [ -n "$MODEL_NUM" ]; then
    if [ "$SERVER_TYPE" = "lmstudio" ]; then
        MODEL=$(curl -s "$LLM_SERVER_URL/v1/models" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('data', [])
if int('$MODEL_NUM') <= len(models):
    print(models[int('$MODEL_NUM')-1].get('id', ''))
" 2>/dev/null)
    else
        MODEL=$(curl -s "$LLM_SERVER_URL/api/tags" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('models', [])
if int('$MODEL_NUM') <= len(models):
    print(models[int('$MODEL_NUM')-1].get('name', ''))
" 2>/dev/null)
    fi
else
    # Use first/default model
    if [ "$SERVER_TYPE" = "lmstudio" ]; then
        MODEL=$(curl -s "$LLM_SERVER_URL/v1/models" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('data', [])
print(models[0].get('id', '') if models else '')
" 2>/dev/null)
    else
        MODEL=$(curl -s "$LLM_SERVER_URL/api/tags" | python3 -c "
import sys, json
models = json.load(sys.stdin).get('models', [])
print(models[0].get('name', '') if models else '')
" 2>/dev/null)
    fi
fi

if [ -z "$MODEL" ]; then
    echo "❌ Could not select model"
    exit 1
fi

echo ""
echo "✓ Using model: $MODEL"
echo "✓ Processing on: Mini PC (32GB RAM)"
echo "✓ Interface: Mac Mini"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "Type your message (or 'exit' to quit)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Chat loop
while true; do
    # Get user input
    echo -n "You: "
    read USER_INPUT

    if [ "$USER_INPUT" = "exit" ] || [ "$USER_INPUT" = "quit" ]; then
        echo "👋 Goodbye!"
        break
    fi

    if [ -z "$USER_INPUT" ]; then
        continue
    fi

    # Send to server and display response
    echo -n "AI: "

    if [ "$SERVER_TYPE" = "lmstudio" ]; then
        # LM Studio API
        curl -s "$LLM_SERVER_URL/v1/chat/completions" \
            -H "Content-Type: application/json" \
            -d "{
                \"model\": \"$MODEL\",
                \"messages\": [{\"role\": \"user\", \"content\": \"$USER_INPUT\"}],
                \"temperature\": 0.7,
                \"max_tokens\": 2000,
                \"stream\": false
            }" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    content = data.get('choices', [{}])[0].get('message', {}).get('content', 'No response')
    print(content)
except:
    print('[Error: Could not parse response]')
"
    else
        # Ollama API
        curl -s "$LLM_SERVER_URL/api/generate" \
            -d "{
                \"model\": \"$MODEL\",
                \"prompt\": \"$USER_INPUT\",
                \"stream\": false
            }" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('response', 'No response'))
except:
    print('[Error: Could not parse response]')
"
    fi

    echo ""
done
