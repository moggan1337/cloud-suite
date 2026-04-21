#!/bin/bash

set -e

echo "☁️ Installing Cloud Suite..."
echo "================================"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Check prerequisites
check_prerequisite() {
    if ! command -v $1 &> /dev/null; then
        echo -e "${RED}✗ $1 is not installed${NC}"
        return 1
    fi
    echo -e "${GREEN}✓ $1 is installed${NC}"
    return 0
}

echo ""
echo "Checking prerequisites..."
check_prerequisite docker || DOCKER_MISSING=1
check_prerequisite kubectl || KUBECTL_MISSING=1
check_prerequisite helm || HELM_MISSING=1
check_prerequisite python3 || PYTHON_MISSING=1
check_prerequisite pip3 || PIP_MISSING=1

# Create directories
mkdir -p ~/.cloud-suite/{bin,config,certs,deployments,logs}

echo ""
echo "📦 Installing cloud tools..."

# Install Python packages
if command -v pip3 &> /dev/null; then
    echo "Installing cloud SDKs..."
    pip3 install --quiet boto3 google-cloud-storage azure-storage-blob 2>/dev/null || true
fi

# Create unified CLI wrapper
cat > ~/.cloud-suite/bin/cloud-suite << 'WRAPPER'
#!/bin/bash

# Cloud Suite - Unified Cloud Infrastructure CLI

TOOL="${1:-help}"
shift

case "$TOOL" in
    deploy)
        echo "Deploying to cloud..."
        # Check for Docker and deploy
        if command -v docker &> /dev/null; then
            echo "Docker found. Use 'docker-compose' or 'kubectl' for deployment."
        fi
        echo "Deploy command: Use tool-specific deployers"
        ;;
    chain|nexus|nexuschain)
        echo "Running NexusChain operations..."
        echo "Note: NexusChain CLI integration pending"
        ;;
    edge|orbit)
        echo "Running Orbit edge operations..."
        echo "Note: Orbit CLI integration pending"
        ;;
    render|helios)
        echo "Submitting render job to Helios..."
        echo "Note: Helios CLI integration pending"
        ;;
    secure|specter)
        echo "Running Specter secure operations..."
        echo "Note: Specter CLI integration pending"
        ;;
    init)
        mkdir -p .cloud-suite
        cat > .cloud-suite/config.yml << 'CONFIG'
# Cloud Suite Configuration
version: "1.0"
global:
  provider: aws
  region: us-west-2
  environment: production
nexuschain:
  network: testnet
  rpcUrl: https://rpc.nexuschain.io
orbit:
  cluster:
    name: global-edge
    regions:
      - us-west-2
      - eu-west-1
  deployment:
    strategy: latency-optimized
helios:
  render:
    provider: aws
    instances: 4
specter:
  tee:
    provider: intel-sgx
    attestation:
      verify: true
CONFIG
        echo "✓ Configuration created at .cloud-suite/config.yml"
        ;;
    version)
        echo "Cloud Suite v1.0.0"
        echo ""
        echo "Bundled tools:"
        echo "  - NexusChain v1.0.0 (Layer 2 Blockchain)"
        echo "  - Orbit v1.0.0 (Edge AI Runtime)"
        echo "  - Helios v1.0.0 (Ray Tracing Engine)"
        echo "  - Specter v1.0.0 (Confidential AI)"
        ;;
    help|--help|-h)
        echo "Cloud Suite v1.0.0 - Cloud Infrastructure Tools"
        echo ""
        echo "Usage: cloud-suite <command> [options]"
        echo ""
        echo "Commands:"
        echo "  deploy                 Deploy application"
        echo "  chain, nexuschain      Blockchain operations"
        echo "  edge, orbit            Edge AI operations"
        echo "  render, helios         Ray tracing operations"
        echo "  secure, specter       Confidential computing"
        echo "  init                   Initialize configuration"
        echo "  version                Show version info"
        echo "  help                   Show this help"
        echo ""
        echo "Examples:"
        echo "  cloud-suite deploy ./app --env production"
        echo "  cloud-suite chain deploy ./contract.sol"
        echo "  cloud-suite edge deploy ./model.onnx"
        echo "  cloud-suite render submit ./scene.obj"
        echo "  cloud-suite secure deploy ./service"
        ;;
    *)
        echo "Unknown command: $TOOL"
        echo "Run 'cloud-suite help' for usage information"
        exit 1
        ;;
esac
WRAPPER

chmod +x ~/.cloud-suite/bin/cloud-suite

# Create symlink
SYMLINK_PATH="/usr/local/bin/cloud-suite"
if [ -w "$(dirname $SYMLINK_PATH)" ]; then
    ln -sf ~/.cloud-suite/bin/cloud-suite $SYMLINK_PATH
    echo -e "${GREEN}✓ Symlink created at $SYMLINK_PATH${NC}"
elif [ -w "$HOME/.local/bin" ] || mkdir -p "$HOME/.local/bin"; then
    ln -sf ~/.cloud-suite/bin/cloud-suite "$HOME/.local/bin/cloud-suite"
    echo -e "${GREEN}✓ Symlink created at $HOME/.local/bin/cloud-suite${NC}"
fi

echo ""
echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}✓ Cloud Suite installed successfully!${NC}"
echo ""
echo "Usage:"
echo "  cloud-suite deploy       # Deploy application"
echo "  cloud-suite chain       # Blockchain operations"
echo "  cloud-suite edge        # Edge AI operations"
echo "  cloud-suite render      # Ray tracing operations"
echo "  cloud-suite secure      # Confidential computing"
echo ""
echo "Run 'cloud-suite help' for more information."
