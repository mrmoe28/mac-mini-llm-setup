# 🚀 Quick Setup Guide - Mac Mini → Mini PC Server

**Goal:** Use your 32GB Mini PC as an LLM server, Mac Mini as coding interface

---

## ⚡ Quick Start (5 Minutes)

### Step 1: On Mini PC (Server)

#### Option A: LM Studio (Recommended)
```bash
1. Open LM Studio
2. Click "Local Server" tab
3. Load a model: qwen2.5-coder:32b
4. Click "Start Server"
5. Note the IP: Find it in System Settings → Network
6. Server will run at: http://YOUR_IP:1234
```

#### Option B: Ollama
```bash
# On Mini PC terminal:
export OLLAMA_HOST=0.0.0.0:11434
ollama serve

# In another terminal:
ollama pull qwen2.5-coder:32b
ollama run qwen2.5-coder:32b
```

---

### Step 2: On Mac Mini (Client)

```bash
# Run the connection script:
cd ~
./connect-to-llm-server.sh

# Follow prompts:
# 1. Enter Mini PC IP (e.g., 192.168.1.100)
# 2. Choose server type (1 for LM Studio, 2 for Ollama)
# 3. Script tests connection automatically

# If successful, you're done!
```

---

### Step 3: Test It!

```bash
# Test 1: Interactive chat
./chat-with-server.sh

# Test 2: Code helper
./code-helper.sh

# Test 3: Simple API test
curl $LLM_SERVER_URL/v1/models
```

---

## 🎯 Daily Usage

### Coding Workflow:

```bash
# 1. Morning: Check connection
source ~/.llm_server_config
curl $LLM_SERVER_URL/v1/models  # Should list models

# 2. Open VS Code/Cursor
code ~/my-project

# 3. Use AI assistance:
#    - Continue extension (configured below)
#    - Or terminal: ./code-helper.sh

# 4. Code away!
#    - All AI processing happens on Mini PC
#    - Your Mac stays fast and responsive
```

---

## 🔧 VS Code / Cursor Integration

### Install Continue Extension:

1. Open VS Code/Cursor
2. Extensions → Search "Continue"
3. Install "Continue - AI Code Assistant"

### Configure Continue:

Create/edit `~/.continue/config.json`:

```json
{
  "models": [
    {
      "title": "Qwen Coder 32B (Mini PC)",
      "provider": "openai",
      "model": "qwen2.5-coder:32b",
      "apiBase": "http://YOUR_MINIPC_IP:1234/v1",
      "apiKey": "sk-dummy-key"
    }
  ],
  "tabAutocompleteModel": {
    "title": "Qwen Coder 7B (Fast)",
    "provider": "openai",
    "model": "qwen2.5-coder:7b",
    "apiBase": "http://YOUR_MINIPC_IP:1234/v1",
    "apiKey": "sk-dummy-key"
  }
}
```

**Replace** `YOUR_MINIPC_IP` with actual IP (e.g., `192.168.1.100`)

### Usage in VS Code:

- **Cmd+L** → Open Continue chat
- **Cmd+Shift+L** → Quick question
- **Highlight code + Cmd+Shift+L** → Ask about selected code
- **Tab** → Autocomplete suggestions

---

## 📋 Common Commands

```bash
# Check server connection
curl $LLM_SERVER_URL/v1/models

# Interactive chat
~/chat-with-server.sh

# Code assistance
~/code-helper.sh

# View server config
cat ~/.llm_server_config

# Edit server settings
nano ~/.llm_server_config
```

---

## 🐛 Troubleshooting

### "Connection refused"
```bash
# On Mini PC:
1. Check server is running (LM Studio or Ollama)
2. Check firewall allows port 1234/11434
3. Get IP: System Settings → Network

# On Mac Mini:
ping YOUR_MINIPC_IP  # Should respond
```

### "Model not found"
```bash
# On Mini PC:
# LM Studio: Load model in UI
# Ollama: ollama pull qwen2.5-coder:32b
```

### "Slow responses"
```bash
# On Mini PC:
# Use smaller model (7b instead of 32b) for faster responses
# Or upgrade RAM if possible
```

---

## 💡 Pro Tips

1. **Best Models for 32GB:**
   - Code: `qwen2.5-coder:32b`, `codellama:34b`
   - General: `llama3.1:70b`, `qwen2.5:72b`
   - Fast: `qwen2.5-coder:7b`

2. **Context Length:**
   - 32GB can handle 32K+ context
   - Great for analyzing large files

3. **Multiple Projects:**
   - Server handles multiple clients
   - Share with other computers on network

4. **Auto-Start Server:**
   - LM Studio: Enable "Start on login"
   - Ollama: Create systemd service / launchd plist

---

## 🎊 What You've Gained

### Mac Mini:
- ✅ No local model loading (instant startup)
- ✅ All 8GB RAM for coding (VS Code, browser, etc.)
- ✅ No GPU strain (stays cool & quiet)
- ✅ Fast & responsive always

### Mini PC:
- ✅ Running HUGE models (32B, 70B)
- ✅ Faster inference (32GB RAM)
- ✅ Better quality responses
- ✅ Dedicated AI powerhouse

---

## 📚 Documentation Files

- `~/LLM_SERVER_ARCHITECTURE.md` - Full architecture details
- `~/SETUP_GUIDE.md` - This file
- `~/GPU_OPTIMIZATION_GUIDE.md` - GPU optimization (if needed)
- `~/.llm_server_config` - Your server settings

---

## 🚀 Next Steps

1. ✅ Connect to Mini PC server
2. ⬜ Install Continue extension in VS Code
3. ⬜ Test code helper scripts
4. ⬜ Configure your favorite models
5. ⬜ Start coding with AI assist!

---

**You're all set! Enjoy coding with your AI assistant powered by Mini PC! 🎉**

Questions? Check the architecture doc: `cat ~/LLM_SERVER_ARCHITECTURE.md`
