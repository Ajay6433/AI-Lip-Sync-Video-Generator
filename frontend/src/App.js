import React, { useState } from 'react';
import axios from 'axios';
import './App.css';

function App() {
  // Step 1: Text to Audio
  const [text, setText] = useState('');
  const [language, setLanguage] = useState('en');
  const [textLoading, setTextLoading] = useState(false);
  const [error, setError] = useState('');
  const [audioUrl, setAudioUrl] = useState('');
  const [audioId, setAudioId] = useState('');
  const [charCount, setCharCount] = useState(0);

  // Step 2: Video Upload
  const [videoFile, setVideoFile] = useState(null);
  const [videoLoading, setVideoLoading] = useState(false);
  const [videoId, setVideoId] = useState('');
  const [videoPreview, setVideoPreview] = useState('');

  // Step 3: Lipsync Generation
  const [lipsyncLoading, setLipsyncLoading] = useState(false);
  const [outputUrl, setOutputUrl] = useState('');
  const [outputId, setOutputId] = useState('');
  const [processStep, setProcessStep] = useState(1); // 1: Generate Audio, 2: Upload Video, 3: Generate Lipsync

  // Step 1: Handle Text to Audio Conversion
  const handleTextChange = (e) => {
    const value = e.target.value;
    setText(value);
    setCharCount(value.length);
  };

  const handleConvert = async (e) => {
    e.preventDefault();
    setError('');
    setAudioUrl('');
    setAudioId('');

    if (!text.trim()) {
      setError('Please enter some text');
      return;
    }

    if (text.length > 5000) {
      setError('Text cannot exceed 5000 characters');
      return;
    }

    setTextLoading(true);

    try {
      const response = await axios.post('/api/convert-text-to-speech', {
        text: text.trim(),
        language: language,
      });

      if (response.data.success) {
        setAudioId(response.data.file_id);
        setAudioUrl(`/api/audio/${response.data.file_id}`);
        setProcessStep(2); // Move to next step
        setError('');
      } else {
        setError('Failed to convert text to speech');
      }
    } catch (err) {
      setError(err.response?.data?.error || 'Error converting text to speech');
    } finally {
      setTextLoading(false);
    }
  };

  // Step 2: Handle Video Upload
  const handleVideoSelect = (e) => {
    const file = e.target.files[0];
    if (file) {
      setVideoFile(file);
      // Show preview for images
      if (file.type.startsWith('image/')) {
        const reader = new FileReader();
        reader.onloadend = () => {
          setVideoPreview(reader.result);
        };
        reader.readAsDataURL(file);
      } else {
        setVideoPreview('');
      }
      setError('');
    }
  };

  const handleUploadVideo = async (e) => {
    e.preventDefault();
    
    if (!videoFile) {
      setError('Please select a video file');
      return;
    }

    setVideoLoading(true);
    const formData = new FormData();
    formData.append('video', videoFile);

    try {
      const response = await axios.post('/api/upload-video', formData, {
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      });

      if (response.data.success) {
        setVideoId(response.data.video_id);
        setProcessStep(3); // Move to lipsync step
        setError('');
      } else {
        setError('Failed to upload video');
      }
    } catch (err) {
      setError(err.response?.data?.error || 'Error uploading video');
    } finally {
      setVideoLoading(false);
    }
  };

  // Step 3: Generate Lipsync
  const handleGenerateLipsync = async (e) => {
    e.preventDefault();

    if (!audioId || !videoId) {
      setError('Missing audio or video ID. Please start from step 1.');
      return;
    }

    setLipsyncLoading(true);

    try {
      const response = await axios.post('/api/generate-lipsync', {
        audio_id: audioId,
        video_id: videoId,
      });

      if (response.data.success) {
        setOutputId(response.data.output_id);
        setOutputUrl(`/api/stream-video/${response.data.output_id}`);
        setError('');
      } else {
        setError('Failed to generate lipsync video');
      }
    } catch (err) {
      setError(err.response?.data?.error || 'Error generating lipsync video');
    } finally {
      setLipsyncLoading(false);
    }
  };

  const handleDownloadOutput = () => {
    if (!outputId) return;
    const link = document.createElement('a');
    link.href = `/api/download-video/${outputId}`;
    link.download = `lipsync_${outputId}.mp4`;
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  const handleReset = () => {
    setText('');
    setLanguage('en');
    setAudioUrl('');
    setAudioId('');
    setCharCount(0);
    setVideoFile(null);
    setVideoId('');
    setVideoPreview('');
    setOutputUrl('');
    setOutputId('');
    setError('');
    setProcessStep(1);
  };

  return (
    <div className="app-container">
      <div className="card">
        <h1>� AI Lip-Sync Video Generator</h1>
        <p className="subtitle">Create lip-synced videos: Text → Audio → Video</p>

        {/* Progress Steps */}
        <div className="progress-steps">
          <div className={`step ${processStep >= 1 ? 'active' : ''} ${processStep > 1 ? 'completed' : ''}`}>
            <div className="step-number">1</div>
            <div className="step-label">Generate Audio</div>
          </div>
          <div className={`step ${processStep >= 2 ? 'active' : ''} ${processStep > 2 ? 'completed' : ''}`}>
            <div className="step-number">2</div>
            <div className="step-label">Upload Video</div>
          </div>
          <div className={`step ${processStep >= 3 ? 'active' : ''} ${processStep > 3 ? 'completed' : ''}`}>
            <div className="step-number">3</div>
            <div className="step-label">Generate Lip-Sync</div>
          </div>
        </div>

        {/* Error Alert */}
        {error && (
          <div className="alert alert-error">
            <span>❌ {error}</span>
          </div>
        )}

        {/* Step 1: Text to Audio */}
        {processStep >= 1 && (
          <div className={`step-section ${processStep === 1 ? 'active' : 'completed'}`}>
            <h2>Step 1: Generate Audio from Text</h2>
            <form onSubmit={handleConvert}>
              <div className="form-group">
                <label htmlFor="language">Language:</label>
                <select
                  id="language"
                  value={language}
                  onChange={(e) => setLanguage(e.target.value)}
                  className="language-select"
                  disabled={textLoading || processStep > 1}
                >
                  <option value="en">English</option>
                  <option value="es">Spanish</option>
                  <option value="fr">French</option>
                  <option value="de">German</option>
                  <option value="it">Italian</option>
                  <option value="pt">Portuguese</option>
                  <option value="ru">Russian</option>
                  <option value="ja">Japanese</option>
                  <option value="zh-cn">Chinese (Simplified)</option>
                  <option value="hi">Hindi</option>
                </select>
              </div>

              <div className="form-group">
                <label htmlFor="text">Text:</label>
                <textarea
                  id="text"
                  value={text}
                  onChange={handleTextChange}
                  placeholder="Enter the text you want to convert to speech..."
                  rows="4"
                  className="textarea"
                  disabled={textLoading || processStep > 1}
                />
                <div className="char-count">
                  {charCount} / 5000 characters
                </div>
              </div>

              {processStep === 1 && (
                <button
                  type="submit"
                  className="btn btn-primary"
                  disabled={textLoading || !text.trim()}
                >
                  {textLoading ? 'Converting...' : '🎤 Convert to Speech'}
                </button>
              )}
            </form>

            {audioUrl && (
              <div className="result-section">
                <h3>✅ Audio Generated</h3>
                <div className="audio-player-container">
                  <audio controls className="audio-player" key={audioUrl}>
                    <source src={audioUrl} type="audio/mpeg" />
                    Your browser does not support the audio element.
                  </audio>
                </div>
                <button
                  onClick={() => {
                    const link = document.createElement('a');
                    link.href = `/api/download/${audioId}`;
                    link.download = `tts_${audioId}.mp3`;
                    document.body.appendChild(link);
                    link.click();
                    document.body.removeChild(link);
                  }}
                  className="btn btn-success btn-small"
                >
                  ⬇️ Download Audio
                </button>
              </div>
            )}
          </div>
        )}

        {/* Step 2: Video Upload */}
        {processStep >= 2 && (
          <div className={`step-section ${processStep === 2 ? 'active' : 'completed'}`}>
            <h2>Step 2: Upload Face Video/Image</h2>
            <form onSubmit={handleUploadVideo}>
              <div className="form-group">
                <label htmlFor="video">Upload Image:</label>
                <p className="info-text">
                  Supported: JPG, PNG, GIF (Max: 2MB)
                </p>
                <input
                  type="file"
                  id="video"
                  onChange={handleVideoSelect}
                  accept=".mp4,.avi,.mov,.mkv,.jpg,.jpeg,.png,.gif"
                  className="file-input"
                  disabled={videoLoading || processStep > 2}
                />
              </div>

              {videoPreview && (
                <div className="video-preview">
                  <img src={videoPreview} alt="Preview" className="preview-image" />
                </div>
              )}

              {videoFile && (
                <div className="file-info">
                  <p>📁 <strong>File:</strong> {videoFile.name}</p>
                  <p>💾 <strong>Size:</strong> {(videoFile.size / (1024 * 1024)).toFixed(2)} MB</p>
                </div>
              )}

              {processStep === 2 && (
                <button
                  type="submit"
                  className="btn btn-primary"
                  disabled={videoLoading || !videoFile}
                >
                  {videoLoading ? 'Uploading...' : '📤 Upload Photo'}
                </button>
              )}
            </form>

            {videoId && (
              <div className="result-section">
                <p className="success-text">✅ Photo uploaded successfully!</p>
              </div>
            )}
          </div>
        )}

        {/* Step 3: Generate Lipsync */}
        {processStep >= 3 && (
          <div className={`step-section ${processStep === 3 ? 'active' : 'completed'}`}>
            <h2>Step 3: Generate Lip-Sync Video</h2>
            <p className="info-text">
              This may take a few minutes depending on video length...
            </p>

            {processStep === 3 && !outputUrl && (
              <button
                onClick={handleGenerateLipsync}
                className="btn btn-primary"
                disabled={lipsyncLoading || !audioId || !videoId}
              >
                {lipsyncLoading ? '⏳ Generating (This may take a while...)' : '🎬 Generate Lip-Sync Video'}
              </button>
            )}

            {outputUrl && (
              <div className="result-section">
                <h3>✅ Lip-Sync Video Generated!</h3>
                <div className="video-player-container">
                  <video
                    controls
                    className="video-player"
                    key={outputUrl}
                    width="100%"
                    height="auto"
                  >
                    <source src={outputUrl} type="video/mp4" />
                    Your browser does not support the video element.
                  </video>
                </div>

                <div className="button-group">
                  <button
                    onClick={handleDownloadOutput}
                    className="btn btn-success"
                  >
                    ⬇️ Download Video
                  </button>
                  <button
                    onClick={handleReset}
                    className="btn btn-secondary"
                  >
                    ↻ Create Another
                  </button>
                </div>
              </div>
            )}
          </div>
        )}

        {/* Reset Button */}
        {processStep > 3 && (
          <div className="button-group">
            <button onClick={handleReset} className="btn btn-secondary">
              ↻ Create Another Video
            </button>
          </div>
        )}
      </div>
    </div>
  );
}

export default App;
