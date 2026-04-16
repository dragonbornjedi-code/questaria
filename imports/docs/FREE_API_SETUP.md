# FREE AI APIs for Ezra's Quest

## 3D Model Generation

### 1. Hunyuan3D (BEST - Fully Open Source by Tencent)
**Cost: $0 forever**

Option A - Via Replicate (easiest):
1. Go to https://replicate.com/tencent/hunyuan3d-2
2. Sign up (free account)
3. Get API token from https://replicate.com/account/api-tokens
4. Add to GitHub Secrets: `REPLICATE_API_TOKEN`

Option B - Run locally (unlimited):
```bash
# Requires GPU with 12GB+ VRAM
pip install torch huggingface_hub
git clone https://github.com/Tencent-Hunyuan/Hunyuan3D-2
cd Hunyuan3D-2
pip install -r requirements.txt
python app.py  # Launches web UI
```

### 2. HexaGen (Free Web API)
1. Go to https://gen.hexa3d.io/free-online-ai-text-to-3d-model-generator
2. Generate models directly - no signup needed
3. Download GLB files directly

### 3. Alpha3D (Free Trial)
1. Sign up at https://www.alpha3d.io
2. Get free trial credits
3. API available for game-ready assets

---

## Image Generation (for concept art before 3D)

### 1. Leonardo.ai (150 tokens/day FREE)
1. Sign up at https://leonardo.ai
2. Go to Settings → API
3. Generate API key
4. Add to secrets: `LEONARDO_API_KEY`

### 2. Playground AI (1000 images/day FREE!)
1. Sign up at https://playground.ai
2. Get API access
3. Add to secrets: `PLAYGROUND_API_KEY`

### 3. Stable Diffusion (UNLIMITED - Local)
```bash
# Install on any machine with GPU
git clone https://github.com/AUTOMATIC1111/stable-diffusion-webui
cd stable-diffusion-webui
./webui.sh --api  # Enables API mode
```

### 4. FLUX (Open Source - Local)
```bash
# Best quality open source image model
pip install diffusers transformers
# Use via Hugging Face or ComfyUI
```

---

## Text/Content Generation (Already Set Up)

### Groq (FREE - Already Active)
- 30 requests/minute free tier
- Fast inference for quest generation
- Environment: `GROQ_API_KEY`

### Gemini (FREE - Already Active)
- Google's AI for research/content
- Environment: `GEMINI_API_KEY`

### Ollama (FREE - Run Locally)
```bash
# Install on any machine
curl -fsSL https://ollama.ai/install.sh | sh
ollama pull llama3.2  # Free, runs offline
```

---

## Voice/Audio

### ElevenLabs (Free Tier)
1. Sign up at https://elevenlabs.io
2. 10,000 characters/month free
3. Clone dragon voice for Ignavarr!
4. Add: `ELEVENLABS_API_KEY`

### Piper TTS (FREE - Local)
- Already integrated in project
- Runs completely offline
- Multiple voice options

---

## GitHub Secrets to Add

```
# 3D Generation
REPLICATE_API_TOKEN=your_token_here

# Image Generation
LEONARDO_API_KEY=your_key_here
PLAYGROUND_API_KEY=your_key_here

# Voice (optional)
ELEVENLABS_API_KEY=your_key_here
```

---

## Automation Pipeline Update

To use Hunyuan3D via Replicate in the automation:

```python
import replicate

def generate_3d_model(prompt: str, output_name: str):
    output = replicate.run(
        "tencent/hunyuan3d-2:latest",
        input={
            "prompt": prompt,
            "output_format": "glb"
        }
    )
    # Download and save the model
    return output
```

---

## Total Monthly FREE Capacity

| Resource | Monthly Limit |
|----------|---------------|
| 3D Models (Hunyuan/Replicate) | ~50-100 |
| Images (Leonardo) | 4,500 |
| Images (Playground) | 30,000! |
| Text Generation (Groq) | Unlimited* |
| Voice (ElevenLabs) | 10,000 chars |
| Local AI (Ollama/SD) | UNLIMITED |

*Rate limited but no monthly cap

---

## Quick Start

1. Sign up for Replicate: https://replicate.com
2. Get token: https://replicate.com/account/api-tokens
3. Add to GitHub Secrets as `REPLICATE_API_TOKEN`
4. The automation will start generating 3D NPCs!
