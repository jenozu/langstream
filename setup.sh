#!/bin/bash

# French A1 Voice Tutor Setup Script
# This script sets up the application environment

set -e  # Exit on any error

echo "🇫🇷 French A1 Voice Tutor - Setup Script"
echo "=========================================="

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Function to print colored output
print_step() {
    echo -e "\n${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if running on supported OS
check_os() {
    print_step "Checking Operating System"
    
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        OS="linux"
        print_success "Detected Linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        OS="macos"
        print_success "Detected macOS"
    else
        print_error "Unsupported operating system: $OSTYPE"
        echo "This script supports Linux and macOS only."
        echo "For Windows, please run initial_setup.py directly."
        exit 1
    fi
}

# Check Python version
check_python() {
    print_step "Checking Python Installation"
    
    if command -v python3 &> /dev/null; then
        PYTHON_VERSION=$(python3 -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')
        print_success "Python $PYTHON_VERSION found"
        
        # Check if version is 3.8 or higher
        if python3 -c 'import sys; exit(0 if sys.version_info >= (3, 8) else 1)'; then
            print_success "Python version is compatible"
        else
            print_error "Python 3.8 or higher is required"
            exit 1
        fi
    else
        print_error "Python 3 not found"
        echo "Please install Python 3.8 or higher"
        exit 1
    fi
}

# Install system dependencies
install_system_deps() {
    print_step "Installing System Dependencies"
    
    if [[ "$OS" == "linux" ]]; then
        # Update package list
        echo "Updating package list..."
        sudo apt-get update
        
        # Install required packages
        echo "Installing system packages..."
        sudo apt-get install -y \
            portaudio19-dev \
            python3-pyaudio \
            ffmpeg \
            espeak \
            espeak-data \
            libespeak1 \
            libespeak-dev \
            festival \
            festvox-kallpc16k \
            alsa-utils \
            pulseaudio \
            python3-pip \
            python3-venv \
            git \
            curl \
            wget
        
        print_success "System dependencies installed"
        
    elif [[ "$OS" == "macos" ]]; then
        # Check if Homebrew is installed
        if command -v brew &> /dev/null; then
            echo "Installing packages with Homebrew..."
            brew install portaudio ffmpeg espeak
            print_success "System dependencies installed"
        else
            print_warning "Homebrew not found"
            echo "Please install Homebrew from https://brew.sh/"
            echo "Then run: brew install portaudio ffmpeg espeak"
        fi
    fi
}

# Create virtual environment
create_venv() {
    print_step "Creating Virtual Environment"
    
    if [ ! -d "venv" ]; then
        echo "Creating virtual environment..."
        python3 -m venv venv
        print_success "Virtual environment created"
    else
        print_success "Virtual environment already exists"
    fi
    
    # Activate virtual environment
    echo "Activating virtual environment..."
    source venv/bin/activate
    
    # Upgrade pip
    echo "Upgrading pip..."
    pip install --upgrade pip
    
    print_success "Virtual environment ready"
}

# Install Python dependencies
install_python_deps() {
    print_step "Installing Python Dependencies"
    
    # Make sure we're in the virtual environment
    source venv/bin/activate
    
    if [ -f "requirements.txt" ]; then
        echo "Installing packages from requirements.txt..."
        pip install -r requirements.txt
        print_success "Python dependencies installed"
    else
        print_warning "requirements.txt not found"
        echo "Installing core packages..."
        pip install streamlit pandas numpy pyttsx3 SpeechRecognition gtts
        print_success "Core packages installed"
    fi
}

# Create directory structure
create_directories() {
    print_step "Creating Directory Structure"
    
    # Create all required directories
    mkdir -p data/{lessons,vocab,dialogues,stories,user_data}
    mkdir -p modules/{quiz,srs,tts,stt,progress}
    mkdir -p components/{ui,flashcards,conversation}
    mkdir -p static/{audio,images,css,js}
    mkdir -p audio/{recordings,tts_cache}
    mkdir -p logs
    mkdir -p models
    mkdir -p backups
    
    # Create __init__.py files
    touch modules/__init__.py
    touch modules/{quiz,srs,tts,stt,progress}/__init__.py
    touch components/__init__.py
    touch components/{ui,flashcards,conversation}/__init__.py
    
    print_success "Directory structure created"
}

# Download models
download_models() {
    print_step "Downloading AI Models"
    
    # Create models directory
    mkdir -p models
    
    # Download Vosk model for offline speech recognition
    VOSK_MODEL="vosk-model-small-fr-0.22"
    VOSK_URL="https://alphacephei.com/vosk/models/${VOSK_MODEL}.zip"
    
    if [ ! -d "models/${VOSK_MODEL}" ]; then
        echo "Downloading Vosk French model (this may take a while)..."
        cd models
        
        if command -v wget &> /dev/null; then
            wget -O "${VOSK_MODEL}.zip" "$VOSK_URL"
        elif command -v curl &> /dev/null; then
            curl -L -o "${VOSK_MODEL}.zip" "$VOSK_URL"
        else
            print_error "Neither wget nor curl found"
            cd ..
            return 1
        fi
        
        echo "Extracting model..."
        unzip "${VOSK_MODEL}.zip"
        rm "${VOSK_MODEL}.zip"
        cd ..
        
        print_success "Vosk model downloaded and extracted"
    else
        print_success "Vosk model already exists"
    fi
}

# Run Python setup script
run_python_setup() {
    print_step "Running Python Setup Script"
    
    # Make sure we're in the virtual environment
    source venv/bin/activate
    
    if [ -f "initial_setup.py" ]; then
        echo "Running initial_setup.py..."
        python initial_setup.py
        print_success "Python setup completed"
    else
        print_warning "initial_setup.py not found, skipping"
    fi
}

# Create startup script
create_startup_script() {
    print_step "Creating Startup Script"
    
    cat > run.sh << 'EOF'
#!/bin/bash
# French A1 Voice Tutor Startup Script

echo "🇫🇷 Starting French A1 Voice Tutor..."
echo "📱 Open your browser to http://localhost:8501"
echo "⏹️  Press Ctrl+C to stop the application"
echo

# Check if virtual environment exists
if [ -d "venv" ]; then
    echo "Activating virtual environment..."
    source venv/bin/activate
else
    echo "⚠️  Virtual environment not found"
    echo "Run setup.sh first to create the environment"
    exit 1
fi

# Check if app.py exists
if [ ! -f "app.py" ]; then
    echo "❌ app.py not found"
    echo "Make sure you're in the correct directory"
    exit 1
fi

# Start the application
echo "🚀 Launching application..."
streamlit run app.py --server.port 8501 --server.address localhost
EOF
    
    chmod +x run.sh
    print_success "Startup script created (run.sh)"
}

# Test installation
test_installation() {
    print_step "Testing Installation"
    
    # Activate virtual environment
    source venv/bin/activate
    
    # Test Python imports
    echo "Testing Python imports..."
    python3 -c "
import sys
modules = ['streamlit', 'pandas', 'numpy', 'speech_recognition', 'pyttsx3']
failed = []

for module in modules:
    try:
        __import__(module)
        print(f'✅ {module}')
    except ImportError as e:
        print(f'❌ {module}: {e}')
        failed.append(module)

if failed:
    print(f'\\nFailed imports: {failed}')
    sys.exit(1)
else:
    print('\\n✅ All imports successful')
"
    
    # Check required files
    echo "Checking required files..."
    required_files=(
        "app.py"
        "requirements.txt"
        "modules/progress/user_progress.py"
        "modules/quiz/quiz_engine.py"
        "modules/srs/srs_engine.py"
    )
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            print_success "$file exists"
        else
            print_error "$file missing"
        fi
    done
}

# Main setup function
main() {
    echo "This script will set up the French A1 Voice Tutor application."
    echo "It will install system dependencies, create a virtual environment,"
    echo "and download required models."
    echo
    
    read -p "Continue with setup? (y/N): " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Setup cancelled."
        exit 0
    fi
    
    # Run setup steps
    check_os
    check_python
    install_system_deps
    create_directories
    create_venv
    install_python_deps
    download_models
    run_python_setup
    create_startup_script
    test_installation
    
    print_step "Setup Complete!"
    echo
    print_success "🎉 French A1 Voice Tutor is ready to use!"
    echo
    echo "To start the application:"
    echo "  ./run.sh"
    echo
    echo "Or manually:"
    echo "  source venv/bin/activate"
    echo "  streamlit run app.py"
    echo
    echo "The app will open in your browser at http://localhost:8501"
    echo
    echo "For help and troubleshooting, check the README.md file."
}

# Run main function
main "$@"

