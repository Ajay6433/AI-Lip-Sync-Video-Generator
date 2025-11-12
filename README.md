# Text to Speech Converter - Full Stack Application

A simple yet elegant text-to-speech application built with Python Flask backend and React frontend. Convert any text to natural-sounding audio in multiple languages.

## 🎯 Features (Phase 1)

- ✅ Convert text to speech using Google's gTTS
- ✅ Support for 10+ languages
- ✅ Browser-based audio player with controls
- ✅ Download generated audio files
- ✅ Character count limit (5000 characters)
- ✅ Clean and responsive UI
- ✅ Error handling and validation
- ✅ CORS enabled for frontend-backend communication

## 📁 Project Structure

```
internshalaAssignment/
├── backend/
│   ├── app.py                 # Flask application
│   ├── requirements.txt        # Python dependencies
│   ├── .env.example           # Environment variables template
│   └── audio_files/           # Generated audio files stored here
└── frontend/
    ├── public/
    │   └── index.html         # HTML entry point
    ├── src/
    │   ├── App.js             # Main React component
    │   ├── App.css            # Styling for App
    │   ├── index.js           # React DOM render
    │   └── index.css          # Global styles
    └── package.json           # Node dependencies
```

## 🚀 Quick Start

### Backend Setup

1. **Navigate to backend directory:**
   ```bash
   cd /home/ajay/Desktop/internshalaAssignment/backend
   ```

2. **Create a virtual environment (optional but recommended):**
   ```bash
   python3 -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies:**
   ```bash
   pip install -r requirements.txt
   ```

4. **Run the Flask server:**
   ```bash
   python app.py
   ```
   The backend will run on `http://localhost:5000`

### Frontend Setup

1. **Navigate to frontend directory:**
   ```bash
   cd /home/ajay/Desktop/internshalaAssignment/frontend
   ```

2. **Install Node dependencies:**
   ```bash
   npm install
   ```

3. **Start the React development server:**
   ```bash
   npm start
   ```
   The frontend will open on `http://localhost:3000`

## 🔌 API Endpoints

### 1. Convert Text to Speech
**POST** `/api/convert-text-to-speech`

**Request Body:**
```json
{
  "text": "Your text here",
  "language": "en"
}
```

**Response:**
```json
{
  "success": true,
  "message": "Audio file generated successfully",
  "file_id": "uuid-string",
  "filename": "uuid-string.mp3",
  "download_url": "/api/download/uuid-string"
}
```

**Supported Languages:**
- en (English)
- es (Spanish)
- fr (French)
- de (German)
- it (Italian)
- pt (Portuguese)
- ru (Russian)
- ja (Japanese)
- zh-cn (Chinese Simplified)
- hi (Hindi)

### 2. Stream Audio File
**GET** `/api/audio/<file_id>`

Returns the audio file for playing in browser.

### 3. Download Audio File
**GET** `/api/download/<file_id>`

Returns the audio file as an attachment for download.

### 4. Health Check
**GET** `/api/health`

Returns server status.

## 🛠️ Technologies Used

### Backend
- **Flask** - Lightweight web framework
- **Flask-CORS** - Cross-Origin Resource Sharing
- **gTTS** - Google Text-to-Speech
- **Python 3.8+**

### Frontend
- **React 18** - UI library
- **Axios** - HTTP client
- **CSS3** - Styling with gradients and animations

## 📝 Environment Variables

Create a `.env` file in the backend folder (optional):
```
FLASK_ENV=development
FLASK_DEBUG=True
```

## ⚠️ Validation & Error Handling

- **Text Validation:**
  - Text cannot be empty
  - Maximum 5000 characters per request
  - Whitespace is trimmed

- **Error Responses:**
  - 400: Bad Request (missing or invalid data)
  - 404: File not found
  - 500: Server error

## 📱 UI Features

1. **Text Input Area:**
   - Real-time character counter
   - Visual feedback for disabled state during conversion

2. **Language Selection:**
   - Dropdown with 10+ languages

3. **Audio Player:**
   - Browser-native audio player with play/pause controls
   - Volume adjustment
   - Timeline scrubber

4. **Download Button:**
   - Direct download of MP3 files
   - Automatic filename generation

5. **Responsive Design:**
   - Mobile-friendly layout
   - Works on desktop, tablet, and mobile devices

## 🎨 Design Features

- Gradient background (purple to pink)
- Smooth animations and transitions
- Clean card-based layout
- Accessible form elements
- Color-coded alerts (error/success)

## 📦 Future Enhancements (Phase 2)

- User authentication
- Audio history and saved files
- Speech speed control
- Multiple audio format support (WAV, OGG, etc.)
- Rate limiting
- File persistence in database
- Real-time conversion progress
- Multiple speaker voices
- Batch conversion
- Audio file management dashboard

## 🐛 Troubleshooting

**Frontend can't connect to backend:**
- Ensure backend is running on port 5000
- Check CORS is properly configured
- Verify proxy setting in `package.json`

**gTTS not working:**
- Check internet connection (gTTS requires internet)
- Verify language code is valid
- Check text is not empty

**Audio not playing:**
- Ensure browser supports MP3 audio
- Check file was generated successfully
- Try a different browser

## 📄 License

This project is open source and available for educational purposes.

---

Made with ❤️ for learning
