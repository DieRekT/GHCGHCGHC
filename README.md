# 🛡️ Martins Point Security v2.1

**Professional Desktop Security Console with Advanced Motion Detection & AI Analytics**

## 🎯 Overview

Martins Point Security is a comprehensive desktop security console designed for professional surveillance applications. It provides real-time camera monitoring, advanced motion detection, AI-powered analytics, and automatic recording capabilities.

### ✨ Key Features

- **🎥 Dual Camera Support** - USB webcams and RTSP IP cameras
- **🧠 AI Motion Detection** - Advanced object detection with sensitivity controls
- **📹 Automatic Recording** - Motion-triggered recording with post-buffer
- **📊 Real-time Analytics** - Object counting and behavioral insights
- **🖥️ Stable Viewport Engine** - Flicker-free, letterboxed camera feeds
- **⚙️ Live Settings** - Instant application of all controls
- **💾 Storage Monitoring** - Real-time disk usage tracking
- **🔒 Bulletproof Reliability** - Robust error handling and recovery

## 🚀 Quick Start

### Prerequisites
- Ubuntu 20.04+ or compatible Linux distribution
- Python 3.10+
- USB webcams or RTSP IP cameras

### Installation
```bash
# Clone repository
git clone <repository-url> MartinsPointSecurity
cd MartinsPointSecurity

# Setup virtual environment
python3 -m venv idview_env
source idview_env/bin/activate
pip install -r requirements.txt

# Launch application
./run_idview.sh
```

## 🎮 Usage

### Basic Operations
1. **Start**: `./run_idview.sh`
2. **Camera Controls**: Use toolbar buttons (⏯️ ⤴️ ⤵️ ➖ ➕ ⛶ 📸 🔗)
3. **Settings**: Click gear icon (⚙️) on camera tiles
4. **Main Settings**: Settings button below camera feeds
5. **Shutdown**: Close window or Ctrl+C

## 🔧 Configuration

### Camera Setup
Edit `config/camera_settings.json`:
```json
{
  "cam0": {
    "device": "/dev/video0",
    "resolution": "1280x720",
    "fps": 30
  },
  "cam1": {
    "device": "/dev/video2",
    "resolution": "1280x720", 
    "fps": 30
  }
}
```

## 📈 Production Deployment

### Systemd Service
```bash
# Create service
sudo systemctl enable martinspoint.service
sudo systemctl start martinspoint.service

# Monitor
sudo systemctl status martinspoint.service
journalctl -u martinspoint.service -f
```

## 🎉 Ready for Production!

**Martins Point Security v2.1** is production-ready with:
- ✅ Stable viewport engine
- ✅ Advanced motion detection
- ✅ Automatic recording
- ✅ AI analytics
- ✅ Real-time monitoring
- ✅ Bulletproof reliability

**Version**: 2.1  
**Build Date**: 2025-09-30  
**Status**: Production Ready ✅
