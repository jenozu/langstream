# French A1 Voice Tutor - Project Structure

## 📁 File/Folder Structure

```
french_a1_tutor/
├── 📄 app.py                          # Main Streamlit application entry point
├── 📄 config.json                     # Application configuration settings
├── 📄 requirements.txt                # Python dependencies
├── 📄 initial_setup.py                # Python setup script
├── 📄 setup.sh                        # Shell setup script (Linux/Mac)
├── 📄 run.sh                          # Application startup script
├── 📄 run.bat                         # Windows startup script
├── 📄 PROJECT_STRUCTURE.md            # This file - project documentation
├── 📄 README.md                       # Main project documentation
├── 📄 .gitignore                      # Git ignore file
│
├── 📁 data/                           # Application data and content
│   ├── 📁 lessons/                    # Lesson content files
│   │   ├── 📄 lesson_1.json          # Greetings and Introductions
│   │   ├── 📄 lesson_2.json          # Numbers 1-20
│   │   └── 📄 lesson_3.json          # Family Members (to be created)
│   │
│   ├── 📁 vocab/                      # Vocabulary databases
│   │   ├── 📄 a1_vocabulary.json     # A1 level vocabulary (70+ words)
│   │   └── 📄 categories.json        # Vocabulary categories
│   │
│   ├── 📁 dialogues/                 # Conversation scenarios
│   │   ├── 📄 cafe_conversation.json
│   │   ├── 📄 directions.json
│   │   └── 📄 shopping.json
│   │
│   ├── 📁 stories/                    # Reading comprehension stories
│   │   ├── 📄 marie_first_day.json   # Marie's arrival story
│   │   ├── 📄 market_visit.json
│   │   └── 📄 winter_quebec.json
│   │
│   └── 📁 user_data/                 # User progress and settings
│       ├── 📄 user_progress.json     # Learning progress tracking
│       ├── 📄 srs_words.json         # Spaced repetition data
│       └── 📄 achievements.json      # User achievements
│
├── 📁 modules/                        # Core application modules
│   ├── 📄 __init__.py
│   │
│   ├── 📁 progress/                   # Progress tracking
│   │   ├── 📄 __init__.py
│   │   └── 📄 user_progress.py       # UserProgress class
│   │
│   ├── 📁 quiz/                       # Quiz and assessment engine
│   │   ├── 📄 __init__.py
│   │   └── 📄 quiz_engine.py         # QuizEngine class
│   │
│   ├── 📁 srs/                        # Spaced Repetition System
│   │   ├── 📄 __init__.py
│   │   └── 📄 srs_engine.py          # SRSEngine class
│   │
│   ├── 📁 tts/                        # Text-to-Speech
│   │   ├── 📄 __init__.py
│   │   └── 📄 tts_engine.py          # TTSEngine class
│   │
│   └── 📁 stt/                        # Speech-to-Text
│       ├── 📄 __init__.py
│       └── 📄 stt_engine.py          # STTEngine class
│
├── 📁 components/                     # UI components
│   ├── 📄 __init__.py
│   │
│   ├── 📁 ui/                         # User interface components
│   │   ├── 📄 __init__.py
│   │   └── 📄 sidebar.py             # Navigation sidebar
│   │
│   ├── 📁 flashcards/                # Flashcard system
│   │   ├── 📄 __init__.py
│   │   └── 📄 flashcard_ui.py        # FlashcardUI class
│   │
│   └── 📁 conversation/              # Conversation practice
│       ├── 📄 __init__.py
│       └── 📄 conversation_mode.py   # ConversationMode class
│
├── 📁 static/                         # Static assets
│   ├── 📁 audio/                      # Audio files
│   ├── 📁 images/                     # Image assets
│   ├── 📁 css/                        # Custom stylesheets
│   └── 📁 js/                         # JavaScript files
│
├── 📁 audio/                          # Audio processing
│   ├── 📁 recordings/                 # User voice recordings
│   └── 📁 tts_cache/                  # TTS audio cache
│
├── 📁 models/                         # AI models
│   ├── 📁 vosk/                       # Vosk speech recognition models
│   ├── 📁 whisper/                    # Whisper models
│   └── 📁 tts/                        # TTS models
│
├── 📁 logs/                           # Application logs
│   ├── 📄 app.log                     # Main application log
│   ├── 📄 voice.log                   # Voice processing log
│   └── 📄 user_activity.log           # User interaction log
│
├── 📁 backups/                        # Data backups
│   ├── 📄 user_data_backup.json
│   └── 📄 progress_backup.json
│
└── 📁 tests/                          # Unit tests (optional)
    ├── 📄 test_quiz_engine.py
    ├── 📄 test_srs_engine.py
    └── 📄 test_user_progress.py
```

## 🔧 Core Components

### Main Application
- **app.py**: Streamlit application with all UI pages and navigation
- **config.json**: Configuration settings for engines, directories, and features

### Learning Modules
- **QuizEngine**: Generates and manages quizzes, translation exercises
- **SRSEngine**: Implements spaced repetition for vocabulary learning
- **UserProgress**: Tracks learning progress, streaks, XP, achievements

### Voice Features
- **TTSEngine**: Text-to-speech for pronunciation and audio playback
- **STTEngine**: Speech-to-text for voice input and pronunciation checking

### UI Components
- **Sidebar**: Navigation and quick stats display
- **FlashcardUI**: Interactive flashcard sessions with SRS integration
- **ConversationMode**: Guided conversation practice scenarios

## 📚 Content Structure

### Lessons
- Structured JSON format with explanations, vocabulary, quizzes
- Cultural insights and Quebec-specific content
- Progressive difficulty from A1 basics to more complex topics

### Vocabulary
- Comprehensive A1-level word database (70+ words)
- Categorized by topic (greetings, numbers, family, etc.)
- Includes pronunciation guides and example sentences

### Stories
- Reading comprehension stories with Quebec cultural context
- Multiple choice questions and vocabulary highlights
- Progressive difficulty and cultural learning

### Conversations
- Scenario-based dialogue practice
- Real-world situations (café, directions, shopping)
- Voice input support and pronunciation feedback

## 🚀 Setup and Installation

### Automated Setup
1. **Linux/Mac**: Run `./setup.sh`
2. **Windows**: Run `initial_setup.py`
3. **Manual**: Install requirements and run `streamlit run app.py`

### Dependencies
- **Core**: Streamlit, pandas, numpy
- **Voice**: pyttsx3, SpeechRecognition, gtts
- **AI**: faster-whisper, coqui-tts
- **Audio**: pyaudio, pydub, librosa

## 🎯 Features Implemented

### ✅ Core Features
- [x] Adaptive lessons with Quebec French focus
- [x] Voice quizzes with STT/TTS integration
- [x] Smart word bank with spaced repetition
- [x] Conversation mode with scenarios
- [x] Story reader with comprehension questions
- [x] Progress tracking with XP and streaks
- [x] Achievement system
- [x] Cultural insights integration

### ✅ Technical Features
- [x] Modular architecture for extensibility
- [x] Self-hosted with offline capability
- [x] Cross-platform compatibility
- [x] Automated setup scripts
- [x] Comprehensive error handling
- [x] Data persistence and backup

### 🔄 Future Enhancements
- [ ] AI-powered conversation partner
- [ ] Advanced pronunciation scoring
- [ ] Multi-language support
- [ ] Mobile app version
- [ ] Cloud synchronization
- [ ] Community content sharing

## 📖 Usage

1. **Start Application**: `./run.sh` or `streamlit run app.py`
2. **Access Interface**: Open browser to `http://localhost:8501`
3. **Begin Learning**: Start with Lesson 1 or take a placement quiz
4. **Practice Daily**: Use voice features and maintain learning streaks
5. **Track Progress**: Monitor XP, achievements, and vocabulary growth

## 🛠️ Development

### Adding New Content
- **Lessons**: Add JSON files to `data/lessons/`
- **Vocabulary**: Update `data/vocab/a1_vocabulary.json`
- **Stories**: Create new files in `data/stories/`
- **Conversations**: Add scenarios to conversation components

### Extending Features
- **New Modules**: Add to `modules/` directory
- **UI Components**: Extend `components/` structure
- **Voice Engines**: Implement new TTS/STT backends
- **Assessment Types**: Extend quiz engine capabilities

This structure provides a solid foundation for a comprehensive French A1 learning application with room for future expansion and customization.

