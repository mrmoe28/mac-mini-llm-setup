#!/bin/bash

# AI Code Helper - Uses Remote Mini PC Server
# Quick code assistance from terminal

# Load server config
if [ -f ~/.llm_server_config ]; then
    source ~/.llm_server_config
else
    echo "❌ Server not configured. Run: ./connect-to-llm-server.sh"
    exit 1
fi

# Function to send code request
ask_ai() {
    local prompt="$1"
    local code="$2"

    local full_prompt
    if [ -n "$code" ]; then
        full_prompt="${prompt}\n\nCode:\n\`\`\`\n${code}\n\`\`\`"
    else
        full_prompt="$prompt"
    fi

    # Detect server type
    if curl -s --max-time 2 "$LLM_SERVER_URL/v1/models" > /dev/null 2>&1; then
        # LM Studio
        curl -s "$LLM_SERVER_URL/v1/chat/completions" \
            -H "Content-Type: application/json" \
            -d "{
                \"model\": \"qwen2.5-coder\",
                \"messages\": [{\"role\": \"user\", \"content\": \"$full_prompt\"}],
                \"temperature\": 0.3,
                \"max_tokens\": 4000,
                \"stream\": false
            }" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data['choices'][0]['message']['content'])
except: pass
"
    else
        # Ollama
        curl -s "$LLM_SERVER_URL/api/generate" \
            -d "{
                \"model\": \"qwen2.5-coder:32b\",
                \"prompt\": \"$full_prompt\",
                \"stream\": false
            }" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(data.get('response', ''))
except: pass
"
    fi
}

# Main menu
echo "🤖 AI Code Helper (Remote Server)"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "What do you need help with?"
echo "  1) Explain code from file"
echo "  2) Review code from file"
echo "  3) Generate code from description"
echo "  4) Fix bugs in code"
echo "  5) Optimize code"
echo "  6) Generate commit message from git diff"
echo "  7) Custom question"
echo ""
read -p "Choose (1-7): " CHOICE

case $CHOICE in
    1)
        read -p "Enter file path: " FILE_PATH
        if [ -f "$FILE_PATH" ]; then
            CODE=$(cat "$FILE_PATH")
            echo ""
            echo "🔍 Analyzing code on Mini PC..."
            echo ""
            ask_ai "Explain what this code does in detail" "$CODE"
        else
            echo "❌ File not found"
        fi
        ;;
    2)
        read -p "Enter file path: " FILE_PATH
        if [ -f "$FILE_PATH" ]; then
            CODE=$(cat "$FILE_PATH")
            echo ""
            echo "🔍 Reviewing code on Mini PC..."
            echo ""
            ask_ai "Review this code for bugs, security issues, and improvements" "$CODE"
        else
            echo "❌ File not found"
        fi
        ;;
    3)
        echo ""
        read -p "Describe what you want to build: " DESCRIPTION
        echo ""
        echo "💻 Generating code on Mini PC..."
        echo ""
        ask_ai "Write clean, well-documented code for: $DESCRIPTION"
        ;;
    4)
        read -p "Enter file path: " FILE_PATH
        if [ -f "$FILE_PATH" ]; then
            CODE=$(cat "$FILE_PATH")
            echo ""
            read -p "Describe the bug: " BUG_DESC
            echo ""
            echo "🐛 Finding and fixing bugs on Mini PC..."
            echo ""
            ask_ai "Fix this bug: $BUG_DESC" "$CODE"
        else
            echo "❌ File not found"
        fi
        ;;
    5)
        read -p "Enter file path: " FILE_PATH
        if [ -f "$FILE_PATH" ]; then
            CODE=$(cat "$FILE_PATH")
            echo ""
            echo "⚡ Optimizing code on Mini PC..."
            echo ""
            ask_ai "Optimize this code for performance and readability" "$CODE"
        else
            echo "❌ File not found"
        fi
        ;;
    6)
        DIFF=$(git diff --cached 2>/dev/null || git diff 2>/dev/null)
        if [ -n "$DIFF" ]; then
            echo ""
            echo "📝 Generating commit message on Mini PC..."
            echo ""
            ask_ai "Generate a concise, conventional commit message for this diff:" "$DIFF"
        else
            echo "❌ No git changes found"
        fi
        ;;
    7)
        echo ""
        read -p "Ask anything: " QUESTION
        echo ""
        echo "💭 Thinking on Mini PC..."
        echo ""
        ask_ai "$QUESTION"
        ;;
    *)
        echo "❌ Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "✅ Processed on Mini PC server"
