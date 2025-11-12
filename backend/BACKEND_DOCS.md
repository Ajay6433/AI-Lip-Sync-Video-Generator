# Backend Documentation

## Architecture Overview

The backend is a Flask-based REST API that handles text-to-speech conversion.

### Key Components

1. **Flask App (`app.py`)**
   - Initializes Flask application with CORS support
   - Creates audio_files directory for storing generated files
   - Handles all HTTP requests

2. **Routes**
   - POST `/api/convert-text-to-speech` - Main conversion endpoint
   - GET `/api/audio/<file_id>` - Stream audio for playback
   - GET `/api/download/<file_id>` - Download audio file
   - GET `/api/health` - Server status check

### Flow Diagram

```
Frontend (React)
     ↓
  Sends POST request with text & language
     ↓
Flask Backend
     ↓
  Validates input (length, empty check)
     ↓
  Generates UUID for file
     ↓
  Uses gTTS to convert text to MP3
     ↓
  Saves to audio_files directory
     ↓
  Returns file_id and audio URL
     ↓
Frontend receives response
     ↓
  Displays audio player with generated file
```

### Error Handling

- **400 Bad Request**: Missing or invalid input data
- **404 Not Found**: Audio file doesn't exist
- **500 Internal Server Error**: Conversion or file system errors

All errors are caught and returned as JSON responses with descriptive messages.

## Dependencies

- **flask** - Web framework
- **flask-cors** - Enable CORS for cross-origin requests
- **gtts** - Google Text-to-Speech library

## Configuration

```python
# Audio storage location
AUDIO_FOLDER = os.path.join(os.path.dirname(__file__), 'audio_files')

# Flask debug mode (development)
app.run(debug=True)

# Server binding
host='0.0.0.0'  # Listen on all interfaces
port=5000       # Default port
```

## Validation Rules

1. **Text Field**
   - Required
   - Cannot be empty or whitespace only
   - Maximum 5000 characters

2. **Language Field**
   - Optional (defaults to 'en')
   - Should be valid language code

## File Storage

- Each generated audio file gets a unique UUID
- Files stored in `backend/audio_files/` directory
- File format: `{uuid}.mp3`
- Files persist on disk for download/playback

## Future Improvements

- Add file cleanup schedule (delete old files)
- Implement file size limits
- Add request rate limiting
- Database integration for file metadata
- User-based file organization
