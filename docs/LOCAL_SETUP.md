# Local Setup Guide (Windows)

## Prerequisites
- **Git** 2.40+
- **Flutter SDK** 3.47+ (with Android SDK / `adb` for device testing)
- **Python** 3.12+ (ensure it is used directly if `python` points to the Windows Store stub)
- **C++17 Compiler + CMake** *(optional, required only to build `engine/`)* — MSYS2 MinGW-w64 or Visual Studio Build Tools

## 1. Clone
```powershell
git clone https://github.com/Aryankashyapnit/RepairLens.git
cd RepairLens
```

## 2. Backend Setup
```powershell
cd backend
C:\Users\<you>\AppData\Local\Programs\Python\Python312\python.exe -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
copy ..\.env.example .env
```
Fill `SUPABASE_URL` and `SUPABASE_SERVICE_KEY` in `backend/.env` locally (never commit `.env`), then run:
```powershell
uvicorn app.main:app --reload --host 127.0.0.1 --port 8000
```

## 3. Flutter Mobile Setup
```powershell
cd ..\mobile
flutter pub get
flutter analyze --no-pub
flutter test --no-pub
flutter run --dart-define=REPAIRLENS_API_BASE_URL=http://127.0.0.1:8000
```

## 4. Physical Android Device (USB Debugging)
```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb reverse tcp:8000 tcp:8000
& $adb install -r build\app\outputs\flutter-apk\app-debug.apk
& $adb shell am start -n com.repairlens.repairlens_mobile/.MainActivity
```

## 5. C++ Diagnostic Engine *(Optional)*
```powershell
cd ..\engine
cmake -S . -B build
cmake --build build
ctest --test-dir build --output-on-failure
```
