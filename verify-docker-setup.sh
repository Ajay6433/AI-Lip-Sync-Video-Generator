#!/bin/bash

# 🐳 Docker Setup Verification Script
# This script checks if everything is ready to run the application in Docker

set -e

echo "=================================================="
echo "🐳 Docker Setup Verification"
echo "=================================================="
echo ""

# Color codes
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Counter
CHECKS_PASSED=0
CHECKS_FAILED=0

# Helper functions
check_passed() {
    echo -e "${GREEN}✓ $1${NC}"
    ((CHECKS_PASSED++))
}

check_failed() {
    echo -e "${RED}✗ $1${NC}"
    ((CHECKS_FAILED++))
}

check_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

check_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

echo "1️⃣  Checking Docker Installation..."
echo "---"

# Check Docker
if command -v docker &> /dev/null; then
    DOCKER_VERSION=$(docker --version)
    check_passed "Docker installed: $DOCKER_VERSION"
else
    check_failed "Docker not found"
    echo "   Install from: https://www.docker.com/products/docker-desktop"
fi

# Check Docker Compose
if command -v docker-compose &> /dev/null; then
    COMPOSE_VERSION=$(docker-compose --version)
    check_passed "Docker Compose installed: $COMPOSE_VERSION"
else
    check_failed "Docker Compose not found"
    echo "   Install from: https://docs.docker.com/compose/install/"
fi

echo ""
echo "2️⃣  Checking Project Files..."
echo "---"

# Check project structure
PROJECT_DIR="/home/ajay/Desktop/internshalaAssignment"

if [ -d "$PROJECT_DIR" ]; then
    check_passed "Project directory found: $PROJECT_DIR"
else
    check_failed "Project directory not found: $PROJECT_DIR"
    exit 1
fi

# Check required files
FILES=(
    "docker-compose.yml"
    "Dockerfile.backend"
    "Dockerfile.frontend"
    "nginx.conf"
    "backend/app.py"
    "backend/requirements.txt"
    "frontend/package.json"
    "Wav2Lip/inference.py"
    "Wav2Lip/checkpoints/wav2lip_gan.pth"
)

for file in "${FILES[@]}"; do
    if [ -f "$PROJECT_DIR/$file" ]; then
        check_passed "Found: $file"
    else
        check_failed "Missing: $file"
    fi
done

echo ""
echo "3️⃣  Checking System Resources..."
echo "---"

# Check available disk space
DISK_FREE=$(df /home/ajay/Desktop | awk 'NR==2 {print $4}')
DISK_NEEDED=20000000  # 20GB in KB

if [ "$DISK_FREE" -gt "$DISK_NEEDED" ]; then
    check_passed "Disk space available: $(numfmt --to=iec $((DISK_FREE * 1024)) 2>/dev/null || echo $DISK_FREE KB)"
else
    check_warning "Low disk space: $(numfmt --to=iec $((DISK_FREE * 1024)) 2>/dev/null || echo $DISK_FREE KB) (need ~20GB)"
fi

# Check RAM (Linux)
if command -v free &> /dev/null; then
    RAM_TOTAL=$(free -m | awk 'NR==2 {print $2}')
    if [ "$RAM_TOTAL" -ge 4096 ]; then
        check_passed "RAM available: ${RAM_TOTAL}MB"
    else
        check_warning "Low RAM: ${RAM_TOTAL}MB (minimum recommended: 4GB)"
    fi
fi

echo ""
echo "4️⃣  Checking Docker Daemon..."
echo "---"

if docker ps &> /dev/null; then
    check_passed "Docker daemon is running"
else
    check_failed "Docker daemon is not running"
    echo "   Try: sudo systemctl start docker"
fi

echo ""
echo "5️⃣  Checking Network Ports..."
echo "---"

# Check if ports are available
check_port() {
    if ! nc -z localhost "$1" 2>/dev/null; then
        check_passed "Port $1 is available"
    else
        check_warning "Port $1 is in use (will be reassigned if needed)"
    fi
}

check_port 80    # Frontend
check_port 5000  # Backend

echo ""
echo "6️⃣  Checking Optional GPU Support..."
echo "---"

if command -v nvidia-smi &> /dev/null; then
    GPU_INFO=$(nvidia-smi --query-gpu=name --format=csv,noheader)
    check_passed "NVIDIA GPU detected: $GPU_INFO"
    check_info "You can use GPU acceleration by setting: WAV2LIP_DEVICE=cuda"
else
    check_info "NVIDIA GPU not detected (CPU mode will be used)"
fi

echo ""
echo "7️⃣  Checking Docker Images..."
echo "---"

# This will be fast if images don't exist yet
IMAGES_COUNT=$(docker images --format "{{.Repository}}" | grep -c "tts-wav2lip" || echo "0")
if [ "$IMAGES_COUNT" -gt 0 ]; then
    check_info "Found $IMAGES_COUNT pre-built Docker images"
    check_info "First run will be faster!"
else
    check_info "No pre-built images yet (will build on first run)"
fi

echo ""
echo "=================================================="
echo "📊 Verification Summary"
echo "=================================================="
echo -e "${GREEN}Passed: $CHECKS_PASSED${NC}"
echo -e "${RED}Failed: $CHECKS_FAILED${NC}"
echo ""

if [ $CHECKS_FAILED -eq 0 ]; then
    echo -e "${GREEN}✅ All checks passed! Ready to run.${NC}"
    echo ""
    echo "Next steps:"
    echo "1. cd $PROJECT_DIR"
    echo "2. docker-compose up --build"
    echo "3. Open http://localhost in your browser"
    echo ""
    exit 0
else
    echo -e "${RED}❌ Some checks failed. Please fix the issues above.${NC}"
    echo ""
    echo "Getting help:"
    echo "- Docker installation: https://docs.docker.com/get-docker/"
    echo "- Docker Compose: https://docs.docker.com/compose/install/"
    echo "- Troubleshooting: See DOCKER_TROUBLESHOOTING.md"
    echo ""
    exit 1
fi
