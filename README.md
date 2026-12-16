# SmartPDF 📄✨

**Offline, AI-Powered PDF Processing Application** — extract, summarize, explain, and generate interactive questions from PDF files using a fully self-hosted AI model. No internet connection or external API required after setup.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat&logo=flutter&logoColor=white)
![Laravel](https://img.shields.io/badge/Laravel-FF2D20?style=flat&logo=laravel&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-47A248?style=flat&logo=mongodb&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?style=flat&logo=docker&logoColor=white)
![Python](https://img.shields.io/badge/Python-3776AB?style=flat&logo=python&logoColor=white)

---

## Overview

SmartPDF runs **entirely offline** — the AI model, PDF extraction, and backend all run locally on your machine via Docker. Once set up, no internet connection is needed to use the app.

Features:

- **Smart Summary** — concise summaries of PDF content
- **Smart Explanation** — simplified explanations in Egyptian Arabic
- **Smart Questions** — generates multiple question types (MCQ, true/false, fill-in-the-blank) from the document
- **Smart Chat** — chat with the uploaded PDF, or chat freely without any document attached
- **Accurate Extraction** — text, equations, tables, and structure extraction with OCR support

---

## Demo Video

-> Watch the full demo here:

https://drive.google.com/file/d/1Xtlv2_L6_u3dJck2EfR88duZriEn77rO/view?usp=sharing

---

## Architecture

| Component | Tech | Role | Port |
|---|---|---|---|
| **Frontend** | Flutter (Web/Desktop/Mobile) | User interface | - |
| **Backend** | Laravel (PHP 8.4) | API & app logic | 8000 |
| **Database** | MongoDB 7 | Data storage | 27017 |
| **AI Model** | Qwen 2.5 7B Instruct (GGUF) | Text generation | 8080 |
| **Model Server** | Python FastAPI | Wrapper around llama.cpp | 8001 |
| **Extractor** | Python FastAPI + Marker/Docling | PDF content extraction | 7070 |

```
┌─────────────┐      ┌─────────────┐      ┌──────────────┐
│   Flutter   │─────▶│   Laravel   │─────▶│   MongoDB    │
│  (Frontend) │      │  (Backend)  │      └──────────────┘
└─────────────┘      └──────┬──────┘
                             │
                ┌────────────┴────────────┐
                ▼                          ▼
        ┌───────────────┐          ┌──────────────┐
        │ Model Server   │          │  Extractor   │
        │  (Port 8001)   │          │ (Port 7070)  │
        └───────┬────────┘          └──────────────┘
                ▼
        ┌───────────────┐
        │  llama.cpp     │
        │  (Port 8080)   │
        └───────────────┘
```

---

## Quick Start (Docker)

### Requirements

| Tool | Link |
|---|---|
| Git | https://git-scm.com/downloads |
| Docker Desktop | https://www.docker.com/products/docker-desktop |
| Flutter SDK | https://docs.flutter.dev/get-started/install |

### 1. Clone the project

```bash
git clone https://github.com/hanyMamdouh10/smartpdf-isolated-stack.git
cd smartpdf-isolated-stack
```

### 2. Download the model (~4.4GB) — one-time setup

```bash
mkdir models

# Linux / Mac:
wget -O models/Qwen2.5-7B-Instruct.Q4_K_M.gguf \
  https://huggingface.co/xshadow142/egyptian-cs-qwen-gguf/resolve/main/Qwen2.5-7B-Instruct.Q4_K_M.gguf

# Windows (PowerShell):
Invoke-WebRequest `
  -Uri "https://huggingface.co/xshadow142/egyptian-cs-qwen-gguf/resolve/main/Qwen2.5-7B-Instruct.Q4_K_M.gguf" `
  -OutFile "models\Qwen2.5-7B-Instruct.Q4_K_M.gguf"
```

### 3. Run Docker

```bash
docker compose up --build -d
docker compose ps
```

### 4. Verify the services

```bash
curl http://localhost:8000          # Laravel
curl http://localhost:8001/health   # Model Server
curl http://localhost:7070/health   # Extractor
curl http://localhost:8080/health   # LLaMA
```

### 5. Run Flutter

```bash
cd frontend
flutter pub get

flutter run -d windows   # Windows Desktop
flutter run -d linux     # Linux Desktop
flutter run -d chrome    # Web
flutter run -d android   # Android Emulator
```

> ⚠️ **Running on a real mobile device:**
> Open `frontend/lib/services/api_service.dart` and change:
> ```dart
> static const String _devMachineIP = '192.168.1.X';
> ```
> to your machine's local IP (`ipconfig` on Windows / `ip addr` on Linux), and make sure the phone is on the same WiFi network.

---

## Ports

| Port | Service |
|---|---|
| `8000` | Laravel Backend API |
| `8001` | Model Server |
| `7070` | PDF Extractor |
| `8080` | LLaMA Server |
| `27017` | MongoDB |

---

## Authentication Flow

1. **Sign Up** — register with name, email, and password
2. **OTP Verification** — confirm the email with a one-time code sent via mail
3. **Sign In** — JWT-based session
4. **Forgot Password** — request a reset OTP
5. **Reset Password** — verify the OTP and set a new password

---

## Project Structure

```
smartpdf-isolated-stack/
├── docker-compose.yml
├── backend/                      ← Laravel API
│   ├── app/Http/Controllers/
│   │   └── FilesController.php   ← MARKER_URL and MODEL_URL defined here
│   ├── config/cors.php
│   └── Dockerfile
├── frontend/                     ← Flutter App
│   ├── lib/
│   │   ├── services/
│   │   │   ├── api_service.dart      ← Platform-aware base URL
│   │   │   └── files_service.dart
│   │   ├── config/api_config.dart
│   │   └── pages/
│   ├── nginx.conf
│   └── pubspec.yaml
├── ai_servers/                   ← Python AI microservices
│   ├── model_server.py           ← talks to llama.cpp
│   ├── extractor_server.py       ← PDF extraction
│   ├── Dockerfile.model
│   └── Dockerfile.extractor
└── models/                       ← Model file (not pushed to GitHub)
    └── Qwen2.5-7B-Instruct.Q4_K_M.gguf
```


---

## Credit

This repository is a copy of the original SmartPDF capstone project by [@shahdayman6](https://github.com/shahdayman6/Final-Project), kept with its full commit history. I was the team and security lead on the project.
