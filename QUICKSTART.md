# 🚀 Quick Start - Text to Speech App

## Run This Now

### Open Terminal 1:
```bash
cd /home/ajay/Desktop/internshalaAssignment/backend
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt
python app.py
```

**You should see:**
```
Running on http://0.0.0.0:5000
```

---

### Open Terminal 2:
```bash
cd /home/ajay/Desktop/internshalaAssignment/frontend
npm install
npm start
```

**Browser opens automatically to http://localhost:3000**

---

## That's It! 🎉

You now have a fully functional text-to-speech web app!

### Test it:
1. Type some text
2. Select a language
3. Click "Convert to Speech"
4. Play the audio or download it

---

## What You Just Created

| Component | Tech | Location |
|-----------|------|----------|
| **Backend API** | Flask + gTTS | `backend/app.py` |
| **Frontend UI** | React | `frontend/src/App.js` |
| **Styling** | CSS3 | `frontend/src/App.css` |

---

## Features Included

✅ Text input (up to 5000 characters)  
✅ 10+ language support  
✅ Audio generation via gTTS  
✅ Browser-based audio player  
✅ Download MP3 files  
✅ Real-time character counter  
✅ Error handling & validation  
✅ Responsive mobile design  

---

## File Locations

```
📁 backend/app.py              ← Flask API server
📁 frontend/src/App.js         ← React main component
📁 frontend/src/App.css        ← Beautiful styling
📁 backend/audio_files/        ← Generated audio storage
```

---

## Need Help?

See **SETUP_GUIDE.md** for:
- Detailed installation steps
- Troubleshooting common issues
- Production deployment
- Port conflict resolution

See **PROJECT_OVERVIEW.md** for:
- Architecture overview
- API documentation
- Technology stack details

---

## What's Next?

Once you test this and everything works, we can add Phase 2 features:
- User accounts & authentication
- Save audio history
- Speech speed control
- Different voice options
- Batch conversion
- And much more!

---

**Let me know when you have both servers running and the app is working! 🎤**
