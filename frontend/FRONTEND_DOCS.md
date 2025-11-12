# Frontend Documentation

## Architecture Overview

The frontend is a React-based single-page application (SPA) that provides an intuitive interface for text-to-speech conversion.

### Key Components

#### App Component (`App.js`)

**State Management:**
```javascript
- text: string               // User input text
- language: string          // Selected language (default: 'en')
- loading: boolean          // Conversion in progress
- error: string             // Error messages
- audioUrl: string          // URL of generated audio file
- fileId: string            // Unique identifier for audio file
- charCount: number         // Character count for display
```

**Methods:**
- `handleTextChange()` - Updates text and character count
- `handleConvert()` - Submits text to backend API
- `handleDownload()` - Downloads MP3 file

### UI Components

1. **Header Section**
   - App title with emoji
   - Subtitle describing functionality

2. **Form Section**
   - Language selector dropdown
   - Text input textarea with character counter
   - Convert button (disabled when loading or text empty)

3. **Error Alert**
   - Red alert box for displaying error messages
   - Appears conditionally when errors occur

4. **Audio Section**
   - Browser-native audio player
   - Download button
   - "Convert Another" button to reset form

### Styling (`App.css`)

**Features:**
- Responsive grid layout
- Gradient backgrounds (purple to blue)
- Smooth animations (slide-up on mount)
- Hover effects on buttons
- Mobile-first design approach
- Focus states for accessibility

**Color Scheme:**
- Primary: #667eea (purple)
- Secondary: #764ba2 (dark purple)
- Success: #11998e to #38ef7d (green gradient)
- Text: #333 (dark gray)
- Backgrounds: White cards with gradient background

### Data Flow

```
User Input
    ↓
handleTextChange() → Update state
    ↓
handleConvert() → Validate input
    ↓
axios.post() → Send to backend
    ↓
Backend processes → Returns file_id
    ↓
Update audioUrl and fileId state
    ↓
Render audio player
    ↓
User plays/downloads audio
```

### API Integration

**Axios Instance:**
- Base URL: `http://localhost:5000` (configured in package.json proxy)
- Uses `/api/convert-text-to-speech` endpoint
- Sends JSON payload with text and language

**Response Handling:**
```javascript
{
  success: true,
  file_id: "uuid-string",
  download_url: "/api/download/uuid-string"
}
```

### Validation

**Client-side Validation:**
- Check if text is empty
- Validate character count (max 5000)
- Disable button if loading or text empty

**Server-side Validation:**
- Backend performs additional validation
- Returns error messages if validation fails

### Features

1. **Real-time Character Counter**
   - Shows current characters / maximum characters
   - Updates as user types

2. **Language Support**
   - Dropdown with 10+ language options
   - Easy language switching

3. **Audio Playback**
   - Native HTML5 audio player
   - Play/pause controls
   - Volume adjustment
   - Timeline scrubber

4. **File Download**
   - One-click download of MP3 files
   - Automatic filename generation
   - Browser handles file saving

5. **User Feedback**
   - Loading state with disabled button
   - Error messages for failed conversions
   - Success indication with audio player

### Responsive Design

**Breakpoints:**
- Desktop: Full width layout
- Tablet: 100% width with padding
- Mobile: Stack buttons vertically, adjust font sizes

### Browser Compatibility

- Chrome/Chromium (recommended)
- Firefox
- Safari
- Edge

**Requirements:**
- ES6 JavaScript support
- HTML5 Audio element support
- Fetch API or Axios

## Future Improvements

- Add loading spinner/progress indicator
- Implement file history/saved files
- Add speech speed control slider
- Support for additional audio formats
- User preferences/settings
- Keyboard shortcuts
- Voice preview before conversion
- Text editing features (undo, redo)
