# 🖥️ Windows Mini PC - LLM Server Setup

**For your 32GB Mini PC running Windows**

---

## 🎯 Goal

Turn your Windows Mini PC into a powerful LLM server that your Mac Mini can connect to for AI assistance.

---

## ⚡ Quick Setup (5 Minutes)

### Option 1: LM Studio (Recommended - GUI)

#### Download & Install:
```powershell
# Open PowerShell as Administrator and run:
# Or just download from: https://lmstudio.ai

# Download LM Studio installer
Start-Process "https://lmstudio.ai"

# After downloading, double-click the installer
```

#### Setup Server:

1. **Open LM Studio**
2. **Download a Model:**
   - Click "Search" (🔍)
   - Search: `qwen2.5-coder`
   - Download: `qwen2.5-coder:32b-instruct-q4_K_M` (recommended for 32GB RAM)

3. **Start Local Server:**
   - Click "Local Server" tab (left sidebar)
   - Select model: `qwen2.5-coder:32b`
   - Click "Start Server"
   - Server runs at: `http://0.0.0.0:1234`

4. **Get Your IP Address:**
```powershell
# Run in PowerShell:
ipconfig | Select-String "IPv4"

# Note your IP (e.g., 192.168.1.100)
# This is what your Mac Mini will connect to
```

5. **Configure Firewall:**
```powershell
# Allow LM Studio through firewall
New-NetFirewallRule -DisplayName "LM Studio Server" -Direction Inbound -LocalPort 1234 -Protocol TCP -Action Allow
```

**✅ Done! Your server is running.**

---

### Option 2: Ollama (Command Line)

#### Install Ollama:
```powershell
# Download and install from: https://ollama.com/download/windows
# Or use winget:
winget install Ollama.Ollama
```

#### Setup Server:
```powershell
# Open PowerShell as Administrator

# 1. Set environment variable to allow network access
[System.Environment]::SetEnvironmentVariable('OLLAMA_HOST', '0.0.0.0:11434', 'Machine')

# 2. Restart PowerShell, then start Ollama
ollama serve

# 3. In a NEW PowerShell window, download model
ollama pull qwen2.5-coder:32b

# 4. Test it's running
ollama run qwen2.5-coder:32b "Hello"
```

#### Configure Firewall:
```powershell
New-NetFirewallRule -DisplayName "Ollama Server" -Direction Inbound -LocalPort 11434 -Protocol TCP -Action Allow
```

#### Auto-Start on Boot:
```powershell
# Create startup task
$action = New-ScheduledTaskAction -Execute "ollama.exe" -Argument "serve"
$trigger = New-ScheduledTaskTrigger -AtStartup
$principal = New-ScheduledTaskPrincipal -UserId "SYSTEM" -LogonType ServiceAccount
Register-ScheduledTask -TaskName "OllamaServer" -Action $action -Trigger $trigger -Principal $principal -Description "Start Ollama LLM Server"
```

---

## 🧪 Test Server

### Check if Server is Running:

**For LM Studio:**
```powershell
# Test local server
curl http://localhost:1234/v1/models

# Test from network
curl http://YOUR_IP:1234/v1/models
```

**For Ollama:**
```powershell
# Test local server
curl http://localhost:11434/api/tags

# Test from network
curl http://YOUR_IP:11434/api/tags
```

### Test from Mac Mini:

Once server is running, go to your Mac Mini and run:
```bash
./connect-to-llm-server.sh
# Enter your Windows PC IP when prompted
```

---

## 📦 Recommended Models for 32GB RAM

### Best for Code (Recommended):
```powershell
# LM Studio: Search and download these in the UI

# Ollama: Pull with commands:
ollama pull qwen2.5-coder:32b      # Best code generation
ollama pull codellama:34b          # Meta's coding model
ollama pull deepseek-coder:33b     # Strong reasoning
ollama pull phind-codellama:34b    # Fast & accurate
```

### General Purpose (Large Models):
```powershell
ollama pull llama3.1:70b           # Huge context, very smart
ollama pull qwen2.5:72b            # Top-tier reasoning
ollama pull mixtral:8x22b          # Fast multi-expert
```

### Fast & Efficient:
```powershell
ollama pull qwen2.5-coder:14b      # Good balance
ollama pull qwen2.5:14b            # Fast general purpose
ollama pull llama3.1:8b            # Lightweight
```

---

## 🔧 Configuration

### LM Studio Advanced Settings:

1. **Server Settings:**
   - Context Length: 32768 (max for 32GB RAM)
   - GPU Layers: Auto (if you have GPU)
   - CPU Threads: 16 (adjust based on your CPU)
   - Port: 1234 (default)

2. **Model Settings:**
   - Temperature: 0.7 (balanced)
   - Max Tokens: 4096
   - Top P: 0.9

### Ollama Environment Variables:
```powershell
# Set these for better performance
[System.Environment]::SetEnvironmentVariable('OLLAMA_NUM_PARALLEL', '2', 'Machine')
[System.Environment]::SetEnvironmentVariable('OLLAMA_MAX_LOADED_MODELS', '2', 'Machine')
[System.Environment]::SetEnvironmentVariable('OLLAMA_FLASH_ATTENTION', '1', 'Machine')

# Restart PowerShell after setting
```

---

## 📊 Monitor Performance

### Task Manager:
```powershell
# Open Task Manager
taskmgr

# Check:
# - CPU usage
# - RAM usage (should see ~20-30GB used with large models)
# - Network activity
```

### PowerShell Monitoring:
```powershell
# Watch RAM usage
while ($true) {
    $mem = Get-WmiObject Win32_OperatingSystem
    $free = [math]::Round($mem.FreePhysicalMemory/1MB, 2)
    $total = [math]::Round($mem.TotalVisibleMemorySize/1MB, 2)
    $used = [math]::Round($total - $free, 2)
    Write-Host "RAM: $used GB / $total GB used" -ForegroundColor Cyan
    Start-Sleep 2
    Clear-Host
}
```

---

## 🐛 Troubleshooting

### Server Won't Start:

**LM Studio:**
```powershell
# Check if port 1234 is in use
netstat -ano | findstr :1234

# Kill process using port
taskkill /PID <PID> /F

# Restart LM Studio
```

**Ollama:**
```powershell
# Check Ollama service
Get-Service Ollama

# Restart service
Restart-Service Ollama

# Or manually:
ollama serve
```

### Mac Mini Can't Connect:

1. **Check Windows Firewall:**
```powershell
# View firewall rules
Get-NetFirewallRule -DisplayName "*LM Studio*"
Get-NetFirewallRule -DisplayName "*Ollama*"

# Re-add if missing
New-NetFirewallRule -DisplayName "LM Studio Server" -Direction Inbound -LocalPort 1234 -Protocol TCP -Action Allow
```

2. **Check IP Address:**
```powershell
# Get your current IP
ipconfig | Select-String "IPv4"

# Make sure Mac Mini is using this IP
```

3. **Test Connection:**
```powershell
# Test server locally first
curl http://localhost:1234/v1/models

# If works locally but not from Mac:
# - Disable Windows Firewall temporarily to test
# - Check router settings
# - Ensure both devices on same network
```

### Poor Performance:

```powershell
# Use smaller models
ollama pull qwen2.5-coder:14b  # Instead of 32b

# Or reduce context length in LM Studio
# Settings → Max Context: 8192 (instead of 32768)

# Check background processes
tasklist | findstr /i "chrome edge firefox"
# Close unnecessary apps
```

---

## ⚙️ Auto-Start Configuration

### LM Studio Auto-Start:

1. **Create Batch File:**
```batch
@echo off
:: Save as: C:\Scripts\start-lmstudio.bat
"C:\Users\%USERNAME%\AppData\Local\Programs\LM Studio\LM Studio.exe"
timeout 30
:: Wait for LM Studio to start, then start server via API if needed
```

2. **Add to Startup:**
```powershell
# Create startup shortcut
$WshShell = New-Object -comObject WScript.Shell
$Shortcut = $WshShell.CreateShortcut("$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\LMStudio.lnk")
$Shortcut.TargetPath = "C:\Scripts\start-lmstudio.bat"
$Shortcut.Save()
```

### Ollama Auto-Start (Already Configured):

Ollama installs as a Windows Service and starts automatically.

To verify:
```powershell
Get-Service Ollama
# Status should be "Running"
# StartType should be "Automatic"
```

---

## 📋 Quick Command Reference

| Task | LM Studio | Ollama |
|------|-----------|--------|
| **Start Server** | Open app → Start Server | `ollama serve` |
| **Test Server** | `curl localhost:1234/v1/models` | `curl localhost:11434/api/tags` |
| **Get IP** | `ipconfig` | `ipconfig` |
| **Add Firewall Rule** | Port 1234 | Port 11434 |
| **Download Model** | UI Search → Download | `ollama pull model-name` |
| **List Models** | UI | `ollama list` |

---

## 🚀 Next Steps

After server is running:

1. **Note your Windows PC IP address**
2. **Go to Mac Mini**
3. **Run:** `./connect-to-llm-server.sh`
4. **Enter Windows PC IP when prompted**
5. **Start coding with AI!**

---

## 🔒 Security Notes

1. **Local Network Only:**
   - Server binds to 0.0.0.0 (all interfaces)
   - Use only on trusted local network
   - Don't expose to internet

2. **No Authentication:**
   - LM Studio/Ollama run without auth by default
   - Fine for local network
   - Consider VPN if accessing remotely

3. **Firewall:**
   - Only allow port 1234/11434
   - Keep Windows Defender enabled
   - Monitor connection logs

---

## 📊 Performance Expectations

With 32GB RAM:

| Model Size | Load Time | Speed | Quality |
|------------|-----------|-------|---------|
| 7B | 2-3 sec | 60-80 tok/sec | Good |
| 14B | 5-7 sec | 40-60 tok/sec | Very Good |
| 32B | 10-15 sec | 20-40 tok/sec | Excellent |
| 70B | 20-30 sec | 10-20 tok/sec | Best |

**Recommended:** Start with 32B models for best quality/speed balance.

---

## ✅ Server Status Checklist

Before connecting Mac Mini, verify:

- [ ] LM Studio/Ollama is running
- [ ] Model is loaded (32B recommended)
- [ ] Server started (check URL in LM Studio or `ollama list`)
- [ ] Firewall rule added
- [ ] IP address noted
- [ ] Tested locally (`curl localhost:1234/v1/models`)

---

**Server is ready! Go to Mac Mini and run `./connect-to-llm-server.sh` 🚀**
