# 🚀 M2 GPU Optimization Guide

## Your Hardware
- **GPU:** Apple M2 (10 cores)
- **RAM:** 8GB Unified Memory
- **Metal:** Version 3 ✓

---

## Quick Start Commands

### 1. Optimize Before Heavy Work
```bash
~/optimize_gpu.sh
```

### 2. Start Ollama with Max GPU
```bash
source ~/.ollama_gpu_config && ollama serve
```

### 3. Monitor GPU Usage
```bash
~/gpu_monitor.sh
# OR for detailed stats:
sudo asitop
```

---

## GPU Settings Applied

### Ollama Configuration
- `OLLAMA_NUM_GPU=999` → Use all GPU layers possible
- `OLLAMA_GPU_OVERHEAD=0` → Minimize GPU overhead
- `OLLAMA_MAX_LOADED_MODELS=1` → Focus GPU on one model at a time
- `OLLAMA_FLASH_ATTENTION=1` → Enable flash attention (faster)
- `OLLAMA_KV_CACHE_TYPE=f16` → Use FP16 for cache (faster)

### LMStudio Configuration
Already optimized with:
- ✅ **llama.cpp Metal backend** (hardware acceleration)
- ✅ **MLX backend** (Apple Silicon optimized)

---

## Best Practices for Max GPU Usage

### 1. **Use Smaller Quantized Models**
With 8GB RAM, use:
- ✅ 7B models with 4-bit quantization (Q4_K_M)
- ✅ 3B models with 8-bit quantization
- ❌ Avoid 13B+ models (will use CPU fallback)

### 2. **Close Background Apps**
```bash
# Before running LLMs:
killall "Google Chrome" "Safari" "Slack" "Discord"
```

### 3. **Use MLX for Inference** (Fastest on M2)
MLX is Apple's framework - 2-3x faster than llama.cpp on M-series chips:
```bash
# In LMStudio, prefer MLX backend for .safetensors models
# For Ollama, models are already optimized
```

### 4. **Batch Size = 1** (Important!)
Lower batch size = more GPU utilization:
- Ollama: Already set via `OLLAMA_NUM_PARALLEL=1`
- LMStudio: Set in model config

### 5. **Use Metal-Optimized Models**
Download models with Metal support:
- ✅ GGUF format (Metal via llama.cpp)
- ✅ MLX format (.safetensors)
- ❌ Pure CPU models

---

## Monitoring Commands

### Check GPU Load
```bash
# Real-time GPU stats
sudo asitop

# Or use Activity Monitor
open -a "Activity Monitor"
# Then: Window → GPU History
```

### Check Model Loading
```bash
# See if model is using GPU
ps aux | grep ollama
# Look for "gpu_layers" in process args
```

### Memory Pressure
```bash
# Check if swapping (bad for GPU)
vm_stat | grep -E "Pages (active|wired|free):"
```

---

## Troubleshooting

### Model Running Slow?
1. Check if using GPU:
   ```bash
   ~/gpu_monitor.sh
   ```
2. Verify model size fits in 8GB
3. Close other apps
4. Run `~/optimize_gpu.sh`

### Out of Memory?
- Use smaller model (7B → 3B)
- Use more aggressive quantization (Q8 → Q4)
- Set context length lower (4096 → 2048)

### GPU Not Being Used?
1. Restart Ollama:
   ```bash
   killall ollama
   source ~/.ollama_gpu_config
   ollama serve
   ```
2. Check Metal support:
   ```bash
   system_profiler SPDisplaysDataType | grep Metal
   ```

---

## Recommended Models for Your M2

### Best Performance (7B Models)
- `ollama run llama3.2:7b` - Balanced speed/quality
- `ollama run mistral:7b-instruct-q4_K_M` - Fast inference
- `ollama run qwen2.5:7b-instruct-q4_K_M` - Great for code

### If You Need Speed (3B Models)
- `ollama run llama3.2:3b` - Very fast
- `ollama run phi3:3.8b` - Good quality/speed ratio

### Avoid (Too Large)
- ❌ 13B+ models (will be slow, memory pressure)
- ❌ Q8 quantization (use Q4 instead)

---

## Daily Workflow

### Morning Setup
```bash
# 1. Optimize system
~/optimize_gpu.sh

# 2. Start monitoring (in separate terminal)
~/gpu_monitor.sh

# 3. Start Ollama
source ~/.ollama_gpu_config && ollama serve
```

### During Work
- Keep only essential apps open
- Use one model at a time
- Monitor memory with Activity Monitor

### End of Day
```bash
# Stop Ollama to free memory
killall ollama

# Re-enable Spotlight (if disabled)
sudo mdutil -a -i on
```

---

## Files Created
- `~/.ollama_gpu_config` - Environment variables
- `~/optimize_gpu.sh` - Pre-work optimization script
- `~/gpu_monitor.sh` - Real-time GPU monitoring
- `~/.zshrc` - Auto-loads GPU settings on terminal start

---

## Quick Reference

| Command | Purpose |
|---------|---------|
| `~/optimize_gpu.sh` | Prepare system for GPU work |
| `~/gpu_monitor.sh` | Monitor GPU in real-time |
| `sudo asitop` | Detailed GPU/CPU/Memory stats |
| `source ~/.ollama_gpu_config` | Load GPU optimizations |
| `ollama ps` | Show loaded models |
| `killall ollama` | Restart Ollama service |

---

**🎯 Your M2 is now optimized for maximum GPU usage!**

For questions or issues, check Activity Monitor → GPU History to see real-time usage.
