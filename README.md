# 💧 WaterFlow — Smart Hydration & Wellness Ecosystem

<p align="center">
  <img src="https://img.shields.io/badge/React_19-20232A?style=for-the-badge&logo=react&logoColor=61DAFB" />
  <img src="https://img.shields.io/badge/Flutter_3-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/TypeScript-007ACC?style=for-the-badge&logo=typescript&logoColor=white" />
  <img src="https://img.shields.io/badge/Tailwind_CSS_v4-38B2AC?style=for-the-badge&logo=tailwind-css&logoColor=white" />
  <img src="https://img.shields.io/badge/Google_Gemini_AI-8E75B2?style=for-the-badge&logo=google&logoColor=white" />
  <img src="https://img.shields.io/badge/Vite-646CFF?style=for-the-badge&logo=vite&logoColor=white" />
</p>

A modern, cross-platform smart hydration tracking and wellness platform designed to help users maintain optimal daily hydration through intelligent logs, visual streak analytics, and personalized AI coaching powered by the **Google Gemini GenAI SDK**.

---

## 🌟 Key Features

- **🤖 AI-Powered Hydration Coach**: Leverages Google Gemini to deliver context-aware, personalized daily intake recommendations based on weather, activity level, and historical intake.
- **📊 Real-Time Analytics & Streaks**: Interactive hydration progress charts built with Recharts, tracking volume consumed, daily goals, and consistency streaks.
- **📱 Cross-Platform Experience**:
  - **Web Dashboard**: High-performance, reactive interface built with React 19, TypeScript, and modern Tailwind CSS v4.
  - **Mobile Client**: Native Flutter companion application (`water_flow`) supporting Android, iOS, and desktop platforms.
- **⚡ Snappy Animations**: Fluid motion and smooth transitions engineered with Framer Motion.
- **📲 QR Code Synchronization**: Easy device pairing and quick water logging via dynamic QR scanning.

---

## 🏗️ Project Architecture

```
waterflow/
├── src/                     # React 19 + TypeScript Web Client
│   ├── App.tsx              # Main application shell & state orchestration
│   ├── flutter_templates.ts # Shared mobile templates & synchronization logic
│   ├── types.ts             # Strict TypeScript domain interfaces
│   └── main.tsx             # Client bootstrap & root rendering
├── water_flow/              # Native Flutter Mobile Client
│   ├── lib/                 # Core Flutter state & widget trees
│   ├── android/             # Native Android configuration
│   ├── ios/                 # Native iOS configuration
│   └── pubspec.yaml         # Flutter dependency manifests
├── public/                  # Static assets & iconography
├── vite.config.ts           # Vite + Tailwind v4 bundling pipeline
└── README.md
```

---

## 🚀 Getting Started

### 1. Web Dashboard (React + TypeScript)

**Prerequisites:** Node.js (v18+)

```bash
# 1. Install dependencies
npm install

# 2. Configure environment variables
cp .env.example .env
# Add your GEMINI_API_KEY to .env

# 3. Start development server
npm run dev
```

The web dashboard will be available at `http://localhost:3000`.

### 2. Mobile App (Flutter)

**Prerequisites:** Flutter SDK (v3.10+)

```bash
# 1. Navigate to Flutter project directory
cd water_flow

# 2. Get dependencies
flutter pub get

# 3. Run on connected device or emulator
flutter run
```

---

## 🛡️ License & Author

Developed by **[Wajih Soltani](https://github.com/MadKing911)**  
Software Developer | Student at Higher Institute of Technological Studies of Charguia (ISET Charguia)  
Connect on **[LinkedIn](https://www.linkedin.com/in/wajih-soltani-100871298/)**
