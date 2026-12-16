# CLI-Anything Catalog & Hardware Tier Guide

> **Machine baseline (current):** 4 CPU cores · 5.6 GiB RAM in WSL2 · ~919 GiB free disk  
> **Goal:** Automate promo/Instagram videos, coding workflows, and studying without bogging down this PC—while keeping the full 82-tool catalog documented in `dotfiles` for a future, more powerful PC.

---

## 1. Quick-Access Routing Table (For AI Agents)

Use this lookup to pick the right CLI for a task and check whether it runs well on the current PC (`light` / `cloud`) or should wait for a stronger machine (`heavy`).

| Task / Intent | Primary CLI(s) | Entry Point | Load / Tier |
| :--- | :--- | :--- | :--- |
| **AI Video Generation (Cloud)** | `generate-veo-video`, `vivideo`, `jimeng` | `cli-hub launch <name>` | `cloud` (Run now) |
| **AI Voiceover / TTS** | `elevenlabs`, `minimax`, `minimax-cli` | `cli-hub launch <name>` | `cloud` (Run now) |
| **AI Music / Jingles** | `suno` | `suno` | `cloud` (Run now) |
| **Auto Subtitles / Captions** | `videocaptioner` | `cli-hub launch videocaptioner` | `light`–`medium` (Run now) |
| **Light Video Cut / Trim / Concat** | `shotcut` (`melt`/`ffmpeg`), `openscreen` | `cli-hub launch <name>` | `light` (Run now; avoid 4K/heavy FX) |
| **Audio Trim / Cleanup** | `audacity` (`sox`) | `cli-hub launch audacity` | `light` (Run now) |
| **Diagrams & Flowcharts** | `mermaid`, `drawio` | `cli-hub launch <name>` | `light` (Run now) |
| **Vector / SVG Graphics** | `inkscape` | `cli-hub launch inkscape` | `light` (Run now) |
| **Batch Image Edits** | `gimp` | `cli-hub launch gimp` | `light`–`medium` (Run now) |
| **Web / Social Automation** | `browser-cdp`, `browser`, `cloakbrowser`, `x-twitter-scraper`, `ve-twini` | `cli-anything-browser-cdp` / `cli-hub launch <name>` | `light`–`medium` (Run now) |
| **Notes & Studying** | `obsidian`, `obsidian-agent-cli`, `zotero`, `joplin`, `calibre` | `obsidian-agent` / `cli-hub launch <name>` | `light` (Run now) |
| **Docs & PDFs** | `libreoffice`, `anygen` | `cli-hub launch <name>` | `light` (Run now) |
| **DevOps / Process / Debug** | `pm2`, `sentry`, `lldb`, `wiremock`, `n8n`, `cc-switch` | `cli-hub launch <name>` | `light` (Run now) |
| **3D Modeling & Rendering** | `blender`, `freecad`, `3mf`, `cloudcompare`, `live2d` | `cli-anything-blender` / `cli-hub launch <name>` | `heavy` (Save heavy renders for new PC) |
| **Heavy Video / Recording** | `kdenlive`, `obs-studio`, `renderdoc` | `cli-hub launch <name>` | `heavy` (Save for new PC) |
| **Local AI Models** | `ollama`, `comfyui`, `openwebui` | `cli-hub launch <name>` | `heavy` (Needs GPU/more RAM; save for new PC) |

---

## 2. Full Classified Inventory (82 Installed CLIs)

### A. Video, Streaming & Promo Content
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `generate-veo-video` | Generate videos with Google Veo 3.1 via Vertex | `cloud` |
| `vivideo` | AI avatar and text-to-video generation | `cloud` |
| `jimeng` | ByteDance AI image & video generation | `cloud` |
| `videocaptioner` | AI-powered speech transcription & video captioning | `light`–`medium` |
| `openscreen` | Screen recording editor (zoom, speed ramps, trim, crop) | `light`–`medium` |
| `shotcut` | Video editing & rendering via `melt`/`ffmpeg` | `light`–`medium` |
| `kdenlive` | Full multitrack video editing & rendering via `melt` | `heavy` |
| `obs-studio` | Create and manage streaming/recording scenes | `heavy` |
| `palmier` | Agent-native harness for Palmier Pro local MCP | `medium` |

### B. Audio, Voice & Music
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `elevenlabs` | Manage ElevenLabs voice agents & TTS | `cloud` |
| `suno` | Generate music from lyrics/style prompts (`suno`) | `cloud` |
| `minimax` | Chat and TTS via MiniMax AI API | `cloud` |
| `minimax-cli` | Manage MiniMax tokens, models, and jobs | `cloud` |
| `audacity` | Audio editing & processing via `sox` | `light` |
| `wavetone` | Audio transcription manifests & processing | `light` |
| `musescore` | Music notation (transpose, export PDF/audio/MIDI) | `light` |

### C. 3D, CAD & Graphics
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `blender` | 3D modeling, animation, and rendering (`cli-anything-blender`) | `heavy` |
| `freecad` | Parametric 3D CAD modeling (`cli-anything-freecad`) | `heavy` |
| `meerk40t` | Laser cutting/engraving kernel (`cli-anything-meerk40t`) | `light` |
| `3mf` | Mesh geometry editor for 3D printing files | `light` |
| `cloudcompare` | 3D point cloud and mesh processing | `heavy` |
| `cloudanalyzer` | Point cloud & trajectory QA (Chamfer/AUC/F1) | `medium` |
| `live2d` | Inspect, edit, and batch-manage Live2D models | `medium` |
| `renderdoc` | GPU frame capture & shader analysis | `heavy` |

### D. Image, Design & Diagrams
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `inkscape` | SVG vector graphics & exports | `light` |
| `gimp` | Batch raster image processing (`gimp -i -b`) | `light`–`medium` |
| `krita` | Digital painting & raster editing via Krita CLI | `heavy` |
| `inkstitch` | Machine-embroidery digitization | `light` |
| `drawio` | Diagram & architecture flowchart creation/export | `light` |
| `mermaid` | Mermaid Live Editor state files & renderer URLs | `light` |
| `anygen` | Generate docs, slides, and websites via AnyGen | `cloud` |

### E. AI, Agents & Automation
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `ollama` | Local LLM inference & model management | `heavy` |
| `comfyui` | AI image generation workflow management | `heavy` |
| `openwebui` | Operate a running OpenWebUI backend | `heavy` |
| `dify-workflow` | Wrapper for Dify workflow DSL editor | `light` |
| `novita` | Access AI models via Novita OpenAI-compatible API | `cloud` |
| `notebooklm` | Experimental NotebookLM harness | `cloud` |
| `n8n` | Workflow automation via n8n REST API (55+ commands) | `light` |
| `macrocli` | Convert GUI workflows into layered macros | `light` |
| `eez-studio` | EEZ Studio, LVGL UI, and SCPI automation | `light` |
| `exa` | AI-powered web search & content extraction | `cloud` |

### F. Studying, Notes & Office
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `obsidian` | Obsidian vault & note management | `light` |
| `obsidian-agent-cli` | Full Obsidian CLI (`obsidian-agent`: canvases, tasks, git) | `light` |
| `zotero` | Reference & paper management (70+ commands) | `light` |
| `joplin` | Note-taking & to-do automation | `light` |
| `siyuan` | Note-taking via SiYuan HTTP API | `light` |
| `mubu` | Outlining via local Mubu desktop | `light` |
| `calibre` | E-book library management & metadata | `light` |
| `libreoffice` | ODF documents, spreadsheets, PDF/DOCX export | `light` |
| `pieces` | Persistent developer memory (`cli-anything-pieces`) | `light` |

### G. Coding, DevOps, Web & Data
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `lldb` | Stateful native debugging with JSON workflows | `light` |
| `pm2` | Node.js process management | `light` |
| `sentry` | Sentry releases, sourcemaps, and debug files | `cloud` |
| `wiremock` | HTTP mock server & stub management | `light` |
| `cc-switch` | Manage AI coding tool provider configs | `light` |
| `jumpserver` | Bastion host management | `light` |
| `eth2-quickstart` | Ethereum node deployment & ops | `heavy` |
| `adguardhome` | DNS ad-blocking & network management | `light` |
| `rms` | Teltonika RMS device management | `cloud` |
| `tigris` | Object storage (buckets, presigned URLs) | `cloud` |
| `chromadb` | Vector database operations | `light` |
| `openrefine` | Data cleaning & operation-history automation | `light` |
| `qgis` | Geospatial project authoring & layout export | `heavy` |
| `unimol_tools` | Molecular property prediction | `heavy` |
| `seaclip` | Kanban board & issue management | `light` |
| `firefly-iii` | Personal finance via Firefly III REST API | `light` |
| `browser-cdp` | Chrome DevTools automation (`cli-anything-browser-cdp`) | `light` |
| `browser` | Browser automation via DOMShell MCP | `light` |
| `cloakbrowser` | Stealth Chromium automation | `medium` |
| `contentful` | Contentful CMS spaces & migrations | `cloud` |
| `sanity` | Sanity CMS studios & datasets | `cloud` |
| `shopify` | Shopify apps, themes & functions | `cloud` |
| `mailchimp` | Mailchimp Marketing API campaigns | `cloud` |
| `tinyfish` | Web search & scraping CLI | `cloud` |
| `web-yu-pri` | Japan Post Web Yu-pri automation | `light` |

### H. Social, Feeds & Communication
| CLI | What it does | Tier |
| :--- | :--- | :--- |
| `x-twitter-scraper` | Twitter/X search, profile & follower exports | `cloud` |
| `ve-twini` | Unified Twitter/X CLI | `cloud` |
| `hacker-feeds-cli` | GitHub Trending, HN, Reddit, Product Hunt feeds | `cloud` |
| `intelwatch` | Competitive intelligence & OSINT | `cloud` |
| `zoom` | Zoom meeting & recording management | `cloud` |
| `feishu` | Lark/Feishu apps & bots | `cloud` |
| `wecom` | WeCom contacts & messaging | `cloud` |

---

## 3. What Underlying Apps to Install Now vs. Save for New PC

Remember: `cli-anything` harnesses are lightweight Python/Node wrappers, **but several of them call a local desktop app** (like `blender`, `ffmpeg`, `gimp`, `inkscape`, `libreoffice`, `obs-studio`). With **4 cores and 5.6 GiB RAM** in WSL, here is the smartest split:

### Install Now (Fast, Lightweight, High-Impact for Promo Videos & Coding)
1. **`ffmpeg` + `sox`** (tiny CLI binaries, zero GUI overhead):
   - Unlocks **`shotcut`**, **`audacity`**, **`videocaptioner`**, and **`openscreen`** for automated cutting, audio cleanup, and captions.
   ```bash
   sudo apt update && sudo apt install -y ffmpeg sox
   ```
2. **Cloud-based AI media tools (0 local CPU/GPU load):**
   - Use **`generate-veo-video`**, **`vivideo`**, **`elevenlabs`**, **`suno`**, and **`minimax`**—all heavy rendering happens in the cloud, so your laptop stays fast.
3. **Lightweight graphics & diagrams:**
   - **`inkscape`** (`sudo apt install -y inkscape`) + **`mermaid`** + **`drawio`** for crisp vector icons, thumbnails, and architecture diagrams.
4. **Studying & coding:**
   - **`obsidian`** (Windows app + `obsidian-agent` CLI), **`zotero`**, **`pm2`**, **`lldb`**, **`browser-cdp`**.

### Save for Your New PC (Heavy RAM / GPU / CPU)
- **`blender`** (especially Cycles/Eevee 3D renders—will crawl or OOM with 5.6 GiB RAM)
- **`freecad`**, **`qgis`**, **`cloudcompare`** (heavy 3D/GIS memory usage)
- **`kdenlive`** & **`obs-studio`** (multitrack timeline rendering & live screen encoding)
- **`ollama`**, **`comfyui`**, **`openwebui`** (local LLMs & Stable Diffusion need 16–32+ GiB RAM and a dedicated GPU)
- **`krita`** & **`gimp`** (fine for tiny batch edits now, better on 16+ GiB RAM for large canvases)
