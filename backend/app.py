from flask import Flask, request, jsonify, send_file
from flask_cors import CORS
from gtts import gTTS
from werkzeug.utils import secure_filename
import os
import uuid
import subprocess
import shutil
from datetime import datetime
from pathlib import Path

app = Flask(__name__)
CORS(app)

# Configure folders
AUDIO_FOLDER = os.path.join(os.path.dirname(__file__), 'audio_files')
VIDEO_FOLDER = os.path.join(os.path.dirname(__file__), 'video_files')
UPLOADED_VIDEO_FOLDER = os.path.join(os.path.dirname(__file__), 'uploaded_videos')
OUTPUT_VIDEO_FOLDER = os.path.join(os.path.dirname(__file__), 'output_videos')
WAV2LIP_PATH = os.path.join(os.path.dirname(__file__), '..', 'Wav2Lip')
WAV2LIP_CHECKPOINT = os.path.join(WAV2LIP_PATH, 'checkpoints', 'wav2lip_gan.pth')

# Create necessary directories
for folder in [AUDIO_FOLDER, VIDEO_FOLDER, UPLOADED_VIDEO_FOLDER, OUTPUT_VIDEO_FOLDER]:
    if not os.path.exists(folder):
        os.makedirs(folder)

app.config['AUDIO_FOLDER'] = AUDIO_FOLDER
app.config['VIDEO_FOLDER'] = VIDEO_FOLDER
app.config['UPLOADED_VIDEO_FOLDER'] = UPLOADED_VIDEO_FOLDER
app.config['OUTPUT_VIDEO_FOLDER'] = OUTPUT_VIDEO_FOLDER
app.config['MAX_CONTENT_LENGTH'] = 500 * 1024 * 1024  # 500MB max file size
ALLOWED_EXTENSIONS = {'mp4', 'avi', 'mov', 'mkv', 'flv', 'jpg', 'jpeg', 'png', 'gif'}

def allowed_file(filename):
    return '.' in filename and filename.rsplit('.', 1)[1].lower() in ALLOWED_EXTENSIONS


@app.route('/api/convert-text-to-speech', methods=['POST'])
def convert_text_to_speech():
    """
    Convert text to speech using gTTS
    Expected JSON: {"text": "Your text here", "language": "en"}
    """
    try:
        data = request.get_json()
        
        # Validate input
        if not data or 'text' not in data:
            return jsonify({'error': 'Text field is required'}), 400
        
        text = data.get('text', '').strip()
        language = data.get('language', 'en')
        
        if not text:
            return jsonify({'error': 'Text cannot be empty'}), 400
        
        if len(text) > 5000:
            return jsonify({'error': 'Text cannot exceed 5000 characters'}), 400
        
        # Generate unique filename
        file_id = str(uuid.uuid4())
        filename = f"{file_id}.mp3"
        filepath = os.path.join(app.config['AUDIO_FOLDER'], filename)
        
        # Convert text to speech
        tts = gTTS(text=text, lang=language, slow=False)
        tts.save(filepath)
        
        return jsonify({
            'success': True,
            'message': 'Audio file generated successfully',
            'file_id': file_id,
            'filename': filename,
            'download_url': f'/api/download/{file_id}'
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/download/<file_id>', methods=['GET'])
def download_audio(file_id):
    """
    Download the generated audio file
    """
    try:
        filename = f"{file_id}.mp3"
        filepath = os.path.join(app.config['AUDIO_FOLDER'], filename)
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'File not found'}), 404
        
        return send_file(
            filepath,
            mimetype='audio/mpeg',
            as_attachment=True,
            download_name=f"tts_{file_id}.mp3"
        )
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/audio/<file_id>', methods=['GET'])
def stream_audio(file_id):
    """
    Stream the audio file for playing in browser
    """
    try:
        filename = f"{file_id}.mp3"
        filepath = os.path.join(app.config['AUDIO_FOLDER'], filename)
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'File not found'}), 404
        
        return send_file(
            filepath,
            mimetype='audio/mpeg'
        )
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/upload-video', methods=['POST'])
def upload_video():
    """
    Upload a video file for Wav2Lip processing
    """
    try:
        if 'video' not in request.files:
            return jsonify({'error': 'No video file provided'}), 400
        
        file = request.files['video']
        
        if file.filename == '':
            return jsonify({'error': 'No file selected'}), 400
        
        if not allowed_file(file.filename):
            return jsonify({'error': 'Invalid file format. Allowed: mp4, avi, mov, mkv, jpg, jpeg, png, gif'}), 400
        
        # Generate unique filename
        file_id = str(uuid.uuid4())
        file_ext = file.filename.rsplit('.', 1)[1].lower()
        filename = f"{file_id}.{file_ext}"
        filepath = os.path.join(app.config['UPLOADED_VIDEO_FOLDER'], filename)
        
        # Save file
        file.save(filepath)
        
        # Get file size
        file_size = os.path.getsize(filepath) / (1024 * 1024)  # in MB
        
        return jsonify({
            'success': True,
            'message': 'Video uploaded successfully',
            'video_id': file_id,
            'filename': filename,
            'file_size': f"{file_size:.2f} MB"
        }), 200
        
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/generate-lipsync', methods=['POST'])
def generate_lipsync():
    """
    Generate lipsync video using Wav2Lip
    Expected JSON: {
        "audio_id": "audio_file_id",
        "video_id": "video_file_id"
    }
    """
    try:
        data = request.get_json()
        
        if not data or 'audio_id' not in data or 'video_id' not in data:
            return jsonify({'error': 'audio_id and video_id are required'}), 400
        
        audio_id = data.get('audio_id')
        video_id = data.get('video_id')
        
        # Find audio file
        audio_file = f"{audio_id}.mp3"
        audio_path = os.path.join(app.config['AUDIO_FOLDER'], audio_file)
        
        if not os.path.exists(audio_path):
            return jsonify({'error': f'Audio file not found: {audio_id}'}), 404
        
        # Find video file
        video_path = None
        uploaded_video_dir = app.config['UPLOADED_VIDEO_FOLDER']
        for file in os.listdir(uploaded_video_dir):
            if file.startswith(video_id):
                video_path = os.path.join(uploaded_video_dir, file)
                break
        
        if not video_path or not os.path.exists(video_path):
            return jsonify({'error': f'Video file not found: {video_id}'}), 404
        
        # Generate output filename
        output_id = str(uuid.uuid4())
        output_file = f"result_{output_id}.mp4"
        output_path = os.path.join(app.config['OUTPUT_VIDEO_FOLDER'], output_file)
        
        # Build Wav2Lip command using the Wav2Lip environment's python
        # Try to use the Wav2Lip env python, fallback to system python
        wav2lip_python = os.path.join(WAV2LIP_PATH, 'env', 'bin', 'python')
        
        # If env python doesn't exist, try to use system python with Wav2Lip path
        if not os.path.exists(wav2lip_python):
            wav2lip_python = 'python3'
        
        wav2lip_command = [
            wav2lip_python, 'inference.py',
            '--checkpoint_path', WAV2LIP_CHECKPOINT,
            '--face', video_path,
            '--audio', audio_path,
            '--outfile', output_path
        ]
        
        # Create temp directory for Wav2Lip
        wav2lip_temp = os.path.join(WAV2LIP_PATH, 'temp')
        if not os.path.exists(wav2lip_temp):
            os.makedirs(wav2lip_temp)
        
        # Prepare environment variables
        env = os.environ.copy()
        # Add Wav2Lip to Python path so modules can be imported
        wav2lip_path_env = env.get('PYTHONPATH', '')
        env['PYTHONPATH'] = f"{WAV2LIP_PATH}:{wav2lip_path_env}"
        
        # Run Wav2Lip inference
        try:
            result = subprocess.run(
                wav2lip_command,
                cwd=WAV2LIP_PATH,
                capture_output=True,
                text=True,
                timeout=600,  # 10 minutes timeout
                env=env  # Pass the environment with PYTHONPATH
            )
            
            if result.returncode != 0:
                error_msg = result.stderr if result.stderr else "Unknown error during processing"
                return jsonify({
                    'error': f'Wav2Lip processing failed: {error_msg}',
                    'stderr': result.stderr,
                    'stdout': result.stdout
                }), 500
            
            if not os.path.exists(output_path):
                return jsonify({'error': 'Output video was not generated'}), 500
            
            # Get output file size
            file_size = os.path.getsize(output_path) / (1024 * 1024)  # in MB
            
            return jsonify({
                'success': True,
                'message': 'Lipsync video generated successfully',
                'output_id': output_id,
                'filename': output_file,
                'file_size': f"{file_size:.2f} MB",
                'download_url': f'/api/download-video/{output_id}',
                'stream_url': f'/api/stream-video/{output_id}'
            }), 200
            
        except subprocess.TimeoutExpired:
            return jsonify({'error': 'Processing timeout - video too long or system overloaded'}), 500
        except Exception as e:
            return jsonify({'error': f'Processing error: {str(e)}'}), 500
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/stream-video/<output_id>', methods=['GET'])
def stream_video(output_id):
    """
    Stream the generated video file for playing in browser
    """
    try:
        # Find the video file
        output_dir = app.config['OUTPUT_VIDEO_FOLDER']
        video_file = None
        
        for file in os.listdir(output_dir):
            if file.startswith(f"result_{output_id}"):
                video_file = file
                break
        
        if not video_file:
            return jsonify({'error': 'Video not found'}), 404
        
        filepath = os.path.join(output_dir, video_file)
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'File not found'}), 404
        
        return send_file(
            filepath,
            mimetype='video/mp4'
        )
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/download-video/<output_id>', methods=['GET'])
def download_video(output_id):
    """
    Download the generated video file
    """
    try:
        # Find the video file
        output_dir = app.config['OUTPUT_VIDEO_FOLDER']
        video_file = None
        
        for file in os.listdir(output_dir):
            if file.startswith(f"result_{output_id}"):
                video_file = file
                break
        
        if not video_file:
            return jsonify({'error': 'Video not found'}), 404
        
        filepath = os.path.join(output_dir, video_file)
        
        if not os.path.exists(filepath):
            return jsonify({'error': 'File not found'}), 404
        
        return send_file(
            filepath,
            mimetype='video/mp4',
            as_attachment=True,
            download_name=f"lipsync_{output_id}.mp4"
        )
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/cleanup/<file_type>/<file_id>', methods=['DELETE'])
def cleanup_file(file_type, file_id):
    """
    Delete a file to save space
    file_type: audio, video, output
    """
    try:
        if file_type == 'audio':
            filepath = os.path.join(app.config['AUDIO_FOLDER'], f"{file_id}.mp3")
        elif file_type == 'video':
            folder = app.config['UPLOADED_VIDEO_FOLDER']
            filepath = None
            for file in os.listdir(folder):
                if file.startswith(file_id):
                    filepath = os.path.join(folder, file)
                    break
        elif file_type == 'output':
            folder = app.config['OUTPUT_VIDEO_FOLDER']
            filepath = None
            for file in os.listdir(folder):
                if file.startswith(f"result_{file_id}"):
                    filepath = os.path.join(folder, file)
                    break
        else:
            return jsonify({'error': 'Invalid file type'}), 400
        
        if filepath and os.path.exists(filepath):
            os.remove(filepath)
            return jsonify({'success': True, 'message': 'File deleted'}), 200
        else:
            return jsonify({'error': 'File not found'}), 404
            
    except Exception as e:
        return jsonify({'error': str(e)}), 500


@app.route('/api/health', methods=['GET'])
def health_check():
    """
    Health check endpoint
    """
    return jsonify({
        'status': 'Backend is running',
        'audio_folder': app.config['AUDIO_FOLDER'],
        'video_folder': app.config['UPLOADED_VIDEO_FOLDER'],
        'output_folder': app.config['OUTPUT_VIDEO_FOLDER'],
        'wav2lip_ready': os.path.exists(WAV2LIP_CHECKPOINT)
    }), 200


if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
