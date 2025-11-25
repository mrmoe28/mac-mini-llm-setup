# 🖥️ Dual Mac LLM Server Architecture

**Setup:** Mac Mini (Client) + Mini PC (Server)

---

## 🏗️ Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                     YOUR NETWORK                            │
│                                                             │
│  ┌──────────────────────┐         ┌────────────────────┐  │
│  │   Mac Mini M2        │   LAN   │   Mini PC          │  │
│  │   (Coding Station)   │◄───────►│   (LLM Server)     │  │
│  │                      │         │                    │  │
│  │  💻 VS Code/Cursor   │         │  🧠 LM Studio      │  │
│  │  💬 Chat Interface   │         │  🤖 Ollama         │  │
│  │  ⌨️  Terminal        │         │  🔥 Models (32GB)  │  │
│  │  📝 Code Editor      │         │                    │  │
│  │                      │         │                    │  │
│  │  RAM: 8GB            │         │  RAM: 32GB         │  │
│  │  Storage: 98GB       │         │  Storage: ???      │  │
│  │  IP: 192.168.1.128   │         │  IP: ???.???.?     │  │
│  └──────────────────────┘         └────────────────────┘  │
│           │                                  │             │
│           │         API Calls                │             │
│           │   http://minipc:1234/v1/chat    │             │
│           └─────────────────────────────────►│             │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## 🎯 Your Perfect Use Cases

### 1. **Code Assistance (Primary Use)**
**Scenario:** Writing code in VS Code/Cursor on Mac Mini

```bash
# Mac Mini (Client):
- You type code in VS Code
- Press hotkey for AI assist
- Request sent to Mini PC server

# Mini PC (Server):
- Receives: "Explain this React component"
- Runs: qwen2.5-coder:32b (large model!)
- Returns: Detailed explanation
- Mac Mini displays response instantly
```

**Why this works:**
- ✅ Mac Mini stays fast (no heavy model loading)
- ✅ Mini PC uses 32GB RAM for BIG models
- ✅ You can run 13B, 32B, even 70B models!
- ✅ Mac Mini just sends text, gets text back

---

### 2. **Code Generation**
**Scenario:** Generate boilerplate code

```javascript
// You in VS Code (Mac Mini):
// Select text: "Create a REST API for user authentication"
// Trigger AI assistant

// Mini PC processes with codellama:34b
// Returns: Full Express.js + JWT implementation
// Appears in your editor instantly
```

---

### 3. **Code Review**
**Scenario:** Get AI code review before commit

```bash
# Mac Mini Script:
git diff | curl -X POST http://minipc:1234/v1/chat \
  -d '{"model":"qwen2.5-coder:32b","messages":[{"role":"user","content":"Review this code diff for issues"}]}'

# Mini PC runs analysis
# Returns: Security issues, bugs, suggestions
```

---

### 4. **Documentation Generator**
**Scenario:** Auto-generate docs from your code

```bash
# Mac Mini:
cat MyComponent.tsx | your-doc-generator

# Sends to Mini PC
# Mini PC (qwen2.5:32b): Generates full documentation
# Saves to ./docs/MyComponent.md
```

---

### 5. **Interactive Chat While Coding**
**Scenario:** Keep a chat window open for questions

```bash
# Terminal on Mac Mini:
./chat-with-server.sh

> You: "How do I optimize this SQL query?"
> AI (from Mini PC): [Detailed optimization strategies]
> You: "Show me an example"
> AI: [Code example from 32B model]
```

---

### 6. **Commit Message Generator**
**Scenario:** Auto-generate commit messages

```bash
# Mac Mini Git Hook:
git diff --cached | ./generate-commit-msg.sh

# Mini PC generates:
# "feat: Add user authentication with JWT
#  - Implement login/logout endpoints
#  - Add token validation middleware
#  - Create user session management"
```

---

## 🚀 Setup Steps

### Step 1: Configure Mini PC (Server)

#### Option A: LM Studio Server Mode
```bash
# On Mini PC:
1. Open LM Studio
2. Click "Local Server" tab
3. Select model (e.g., qwen2.5-coder:32b)
4. Click "Start Server"
5. Server runs at: http://localhost:1234
```

#### Option B: Ollama Server Mode
```bash
# On Mini PC:
export OLLAMA_HOST=0.0.0.0:11434
ollama serve

# Load your best model:
ollama pull qwen2.5-coder:32b
ollama run qwen2.5-coder:32b
```

---

### Step 2: Configure Mac Mini (Client)

```bash
# Set environment variable pointing to server
echo 'export LLM_SERVER="http://MINIPC_IP:1234"' >> ~/.zshrc
source ~/.zshrc

# Test connection
curl $LLM_SERVER/v1/models
```

---

### Step 3: VS Code / Cursor Integration

#### Install Extensions:
- **Continue** (AI coding assistant)
- **Codeium** (AI autocomplete)
- **GitHub Copilot** (optional)

#### Configure Continue Extension:
```json
// ~/.continue/config.json
{
  "models": [
    {
      "title": "Mini PC - Qwen Coder 32B",
      "provider": "openai",
      "model": "qwen2.5-coder:32b",
      "apiBase": "http://MINIPC_IP:1234/v1",
      "apiKey": "not-needed"
    }
  ]
}
```

---

## 📊 Performance Comparison

| Task | Mac Mini Local (8GB) | Mini PC Server (32GB) |
|------|---------------------|----------------------|
| Model Size | Max 7B | Up to 70B+ |
| Speed | 20-30 tok/sec | 40-60+ tok/sec |
| Context | 4K tokens | 32K+ tokens |
| Multitask | ❌ Slows down | ✅ Mac stays fast |
| Memory | Hits limit | Plenty of room |

---

## 💡 Workflow Example

### Morning Coding Session:

```bash
# 1. Mac Mini: Open VS Code
code ~/my-project

# 2. Mini PC: Start LLM server (automatic/background)
# (LM Studio auto-starts on boot)

# 3. Mac Mini: Test connection
./test-llm-connection.sh
# ✅ Connected to Mini PC
# ✅ Model: qwen2.5-coder:32b loaded

# 4. Start coding!
# - AI autocomplete works
# - Code explanations instant
# - No lag on Mac Mini
# - All processing on Mini PC
```

---

## 🔧 Benefits of This Setup

### For Mac Mini (Client):
- ✅ **Zero model loading** (instant startup)
- ✅ **No RAM pressure** (all 8GB for VS Code)
- ✅ **Fast & responsive** (no background inference)
- ✅ **Battery life** (if portable - less GPU usage)
- ✅ **Clean workspace** (just an API client)

### For Mini PC (Server):
- ✅ **Run HUGE models** (13B, 32B, 70B with 32GB RAM)
- ✅ **Better quality** (larger models = smarter responses)
- ✅ **Faster inference** (more RAM = faster)
- ✅ **Multiple clients** (share with team/devices)
- ✅ **Dedicated resource** (always ready)

---

## 🎯 Recommended Models for 32GB Server

### Code-Specific (Best for your use case):
```bash
# Mini PC should run:
qwen2.5-coder:32b        # Best code model
codellama:34b            # Meta's coding model
deepseek-coder:33b       # Strong reasoning
phind-codellama:34b      # Fast responses
```

### General Purpose:
```bash
llama3.1:70b             # Massive context window
qwen2.5:72b              # Top-tier reasoning
mixtral:8x7b             # Fast multi-expert
```

---

## 🔒 Security Notes

1. **Local Network Only:**
   - Keep server on LAN (192.168.x.x)
   - Don't expose to internet without VPN

2. **Firewall Rules:**
   - Mini PC: Allow port 1234 (LM Studio) or 11434 (Ollama)
   - Mac Mini: No ports needed (client only)

3. **No API Key Needed:**
   - Local network = trusted
   - Save API keys for cloud services

---

## 📝 Quick Reference

| What | Where | Port |
|------|-------|------|
| LM Studio Server | Mini PC | 1234 |
| Ollama Server | Mini PC | 11434 |
| VS Code | Mac Mini | - |
| Chat Scripts | Mac Mini | - |

---

## 🚦 Next Steps

1. **Get Mini PC IP address**
2. **Start LM Studio server on Mini PC**
3. **Run connection test from Mac Mini**
4. **Configure VS Code extension**
5. **Start coding with AI assist!**

---

**This setup gives you:**
- Mac Mini: Fast, clean, coding-focused
- Mini PC: Heavy lifting, big models, always ready
- You: Best of both worlds! 🎉
