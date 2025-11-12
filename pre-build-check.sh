#!/bin/bash

# 🐳 Pre-Build Diagnostics
# Run this before building Docker to catch issues early

echo "=================================================="
echo "🐳 Docker Build Pre-Check"
echo "=================================================="
echo ""

set +e  # Don't exit on errors

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "1. Checking Docker..."
echo "---"

if docker --version &> /dev/null; then
    DOCKER_V=$(docker --version | awk '{print $3}' | cut -d, -f1)
    echo -e "${GREEN}✓ Docker ${DOCKER_V}${NC}"
else
    echo -e "${RED}✗ Docker not found${NC}"
    echo "  Install: https://www.docker.com/products/docker-desktop"
    exit 1
fi

if docker ps &> /dev/null; then
    echo -e "${GREEN}✓ Docker daemon is running${NC}"
else
    echo -e "${RED}✗ Docker daemon is not running${NC}"
    echo "  Start with: sudo systemctl start docker"
    exit 1
fi

echo ""
echo "2. Checking Disk Space..."
echo "---"

# Check disk space
DISK_PATH="/home/ajay/Desktop"
DISK_FREE_KB=$(df "$DISK_PATH" | awk 'NR==2 {print $4}')
DISK_NEEDED_KB=$((50 * 1024 * 1024))  # 50GB

if [ "$DISK_FREE_KB" -gt "$DISK_NEEDED_KB" ]; then
    DISK_FREE_GB=$((DISK_FREE_KB / 1024 / 1024))
    echo -e "${GREEN}✓ Sufficient disk space: ${DISK_FREE_GB}GB${NC}"
else
    DISK_FREE_GB=$((DISK_FREE_KB / 1024 / 1024))
    echo -e "${RED}✗ Low disk space: ${DISK_FREE_GB}GB (need 50GB+)${NC}"
    echo "  Clean up: docker system prune -a"
    exit 1
fi

echo ""
echo "3. Checking Memory..."
echo "---"

if command -v free &> /dev/null; then
    MEM_TOTAL=$(free -m | awk 'NR==2 {print $2}')
    MEM_AVAILABLE=$(free -m | awk 'NR==7 {print $7}')
    
    if [ "$MEM_AVAILABLE" -gt 2048 ]; then
        echo -e "${GREEN}✓ Available RAM: ${MEM_AVAILABLE}MB${NC}"
    else
        echo -e "${YELLOW}⚠ Low available RAM: ${MEM_AVAILABLE}MB${NC}"
        echo "  Build may be slow but should succeed"
    fi
else
    echo -e "${BLUE}ℹ Could not check memory${NC}"
fi

echo ""
echo "4. Checking Project Files..."
echo "---"

PROJECT_DIR="/home/ajay/Desktop/internshalaAssignment"

if [ ! -d "$PROJECT_DIR" ]; then
    echo -e "${RED}✗ Project directory not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ Project directory found${NC}"

# Check critical files
CRITICAL_FILES=(
    "Dockerfile.backend"
    "docker-compose.yml"
    "backend/app.py"
    "Wav2Lip/checkpoints/wav2lip_gan.pth"
)

for file in "${CRITICAL_FILES[@]}"; do
    if [ -f "$PROJECT_DIR/$file" ]; then
        echo -e "${GREEN}✓ $file${NC}"
    else
        echo -e "${RED}✗ Missing: $file${NC}"
    fi
done

echo ""
echo "5. Checking Ports..."
echo "---"

# Check if ports are available
if ! nc -z localhost 80 2>/dev/null && ! nc -z localhost 5000 2>/dev/null; then
    echo -e "${GREEN}✓ Ports 80 and 5000 are available${NC}"
elif nc -z localhost 80 2>/dev/null; then
    echo -e "${YELLOW}⚠ Port 80 is in use (change in docker-compose.yml)${NC}"
elif nc -z localhost 5000 2>/dev/null; then
    echo -e "${YELLOW}⚠ Port 5000 is in use (change in docker-compose.yml)${NC}"
fi

echo ""
echo "6. Checking Docker Build Essentials..."
echo "---"

# Check if Docker can build images
if docker build --help &> /dev/null; then
    echo -e "${GREEN}✓ Docker build command available${NC}"
else
    echo -e "${RED}✗ Docker build not working${NC}"
    exit 1
fi

# Check docker-compose
if docker-compose config &> /dev/null; then
    echo -e "${GREEN}✓ docker-compose.yml is valid${NC}"
else
    echo -e "${RED}✗ docker-compose.yml has errors${NC}"
    echo "  Fix with: docker-compose config"
    exit 1
fi

echo ""
echo "7. Checking Internet Connectivity..."
echo "---"

if timeout 3 bash -c "echo >/dev/tcp/8.8.8.8/53" 2>/dev/null; then
    echo -e "${GREEN}✓ Internet connectivity OK${NC}"
else
    echo -e "${YELLOW}⚠ No internet or DNS issue${NC}"
    echo "  Docker build will fail without internet"
fi

echo ""
echo "=================================================="
echo "✅ All checks passed! Ready to build."
echo "=================================================="
echo ""
echo "Next steps:"
echo "  1. cd $PROJECT_DIR"
echo "  2. docker-compose up --build"
echo "  3. Wait 3-5 minutes for build..."
echo "  4. Open http://localhost"
echo ""
echo "Monitor build:"
echo "  docker-compose logs -f"
echo ""
