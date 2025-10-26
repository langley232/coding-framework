#!/bin/bash
# Instance Setup Script - Cluster Coding Framework
# Installs agents, MCP servers, and dependencies for each instance
#
# Usage: ./setup-instance.sh
# Run this in EACH WSL instance before launching Claude Code

set -e

SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
CLAUDE_DIR="$HOME/.claude"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo -e "${BLUE}"
cat << "EOF"
╔═════════════════════════════════════════════════╗
║   Instance Setup - Cluster Coding Framework    ║
╚═════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo "Setting up Claude Code environment for this instance..."
echo ""

# ============================================================================
# 1. Create Claude directories
# ============================================================================

echo -e "${GREEN}1. Creating Claude Code directories...${NC}"
mkdir -p "$CLAUDE_DIR/agents"
mkdir -p "$CLAUDE_DIR/mcp-servers"
echo "✓ Directories created"
echo ""

# ============================================================================
# 2. Install agents
# ============================================================================

echo -e "${GREEN}2. Installing agents...${NC}"

if [ -d "$PROJECT_DIR/agents" ]; then
    AGENT_COUNT=$(ls -1 "$PROJECT_DIR/agents/"*.md 2>/dev/null | wc -l)
    if [ $AGENT_COUNT -gt 0 ]; then
        cp -v "$PROJECT_DIR/agents/"*.md "$CLAUDE_DIR/agents/"
        echo "✓ Installed $AGENT_COUNT agents"
    else
        echo -e "${YELLOW}⚠ No agent files found in $PROJECT_DIR/agents/${NC}"
    fi
else
    echo -e "${YELLOW}⚠ No agents directory found${NC}"
fi
echo ""

# ============================================================================
# 3. Configure MCP servers
# ============================================================================

echo -e "${GREEN}3. Configuring MCP servers...${NC}"

if [ -f "$PROJECT_DIR/config/mcp-servers.json" ]; then
    cp -v "$PROJECT_DIR/config/mcp-servers.json" "$CLAUDE_DIR/"
    echo "✓ MCP servers configured"
else
    echo -e "${YELLOW}⚠ No MCP server configuration found${NC}"
fi
echo ""

# ============================================================================
# 4. Setup environment variables
# ============================================================================

echo -e "${GREEN}4. Setting up environment...${NC}"

if [ ! -f "$PROJECT_DIR/.env" ]; then
    if [ -f "$PROJECT_DIR/.env.template" ]; then
        cp "$PROJECT_DIR/.env.template" "$PROJECT_DIR/.env"
        echo -e "${YELLOW}⚠ Created .env from template - EDIT IT with your values${NC}"
        echo "  Edit: $PROJECT_DIR/.env"
    else
        echo -e "${YELLOW}⚠ No .env.template found${NC}"
    fi
else
    echo "✓ .env file exists"
fi
echo ""

# ============================================================================
# 5. Install Node.js dependencies
# ============================================================================

echo -e "${GREEN}5. Installing Node.js dependencies...${NC}"

if [ -f "$PROJECT_DIR/package.json" ]; then
    cd "$PROJECT_DIR"

    # Check if node_modules exists
    if [ ! -d "node_modules" ]; then
        echo "Running npm install..."
        npm install
        echo "✓ Dependencies installed"
    else
        echo "✓ Dependencies already installed"
    fi
else
    echo -e "${YELLOW}⚠ No package.json found${NC}"
fi
echo ""

# ============================================================================
# 6. Verify GCP Secret Manager setup
# ============================================================================

echo -e "${GREEN}6. Verifying GCP Secret Manager...${NC}"

if [ -f "$PROJECT_DIR/shared/utils/gcp-secrets.js" ]; then
    echo "✓ GCP Secret Manager utility found"

    # Check if test script exists
    if [ -f "$PROJECT_DIR/test-secrets.js" ]; then
        echo "Testing secret retrieval..."
        node "$PROJECT_DIR/test-secrets.js" || echo -e "${YELLOW}⚠ Secret test failed - check GCP configuration${NC}"
    fi
else
    echo -e "${YELLOW}⚠ GCP Secret Manager utility not found${NC}"
    echo "  Expected: $PROJECT_DIR/shared/utils/gcp-secrets.js"
fi
echo ""

# ============================================================================
# 7. Verify Git configuration
# ============================================================================

echo -e "${GREEN}7. Verifying Git configuration...${NC}"

cd "$PROJECT_DIR"

if [ -d ".git" ]; then
    echo "✓ Git repository initialized"

    # Show remote
    REMOTE=$(git remote get-url origin 2>/dev/null || echo "none")
    echo "  Remote: $REMOTE"

    # Show current branch
    BRANCH=$(git branch --show-current 2>/dev/null || echo "none")
    echo "  Branch: $BRANCH"
else
    echo -e "${YELLOW}⚠ Not a Git repository${NC}"
fi
echo ""

# ============================================================================
# 8. Display instance information
# ============================================================================

echo -e "${GREEN}8. Instance Information:${NC}"
echo ""

# Detect WSL distribution
if grep -q Microsoft /proc/version; then
    WSL_DIST=$(cat /etc/os-release | grep '^NAME=' | cut -d'"' -f2)
    WSL_VERSION=$(cat /etc/os-release | grep '^VERSION=' | cut -d'"' -f2)
    echo "  WSL Distribution: $WSL_DIST $WSL_VERSION"
fi

# Node.js version
if command -v node &> /dev/null; then
    NODE_VERSION=$(node --version)
    echo "  Node.js: $NODE_VERSION"
else
    echo -e "  ${YELLOW}Node.js: Not installed${NC}"
fi

# Claude Code check
if command -v claude &> /dev/null; then
    echo "  Claude Code: Installed ✓"
else
    echo -e "  ${YELLOW}Claude Code: Not found${NC}"
    echo "  Install from: https://claude.ai/code"
fi

echo ""

# ============================================================================
# 9. Setup Summary
# ============================================================================

echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✓ Instance setup complete!${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════${NC}"
echo ""

echo "Installed:"
AGENT_COUNT=$(ls -1 "$CLAUDE_DIR/agents/"*.md 2>/dev/null | wc -l || echo "0")
echo "  - Agents: $AGENT_COUNT in ~/.claude/agents/"

if [ -f "$CLAUDE_DIR/mcp-servers.json" ]; then
    MCP_COUNT=$(jq '.mcpServers | length' "$CLAUDE_DIR/mcp-servers.json" 2>/dev/null || echo "?")
    echo "  - MCP Servers: $MCP_COUNT configured"
fi

if [ -d "$PROJECT_DIR/node_modules" ]; then
    echo "  - Node.js dependencies: Installed"
fi

echo ""
echo "Next Steps:"
echo "  1. Edit .env file if needed (add GCP project, secrets)"
echo "  2. Launch Claude Code: ${BLUE}claude${NC}"
echo "  3. Read QUICK-START.md for instance activation instructions"
echo ""

# ============================================================================
# 10. Create instance marker file
# ============================================================================

# Detect which instance this is based on WSL version
if grep -q "Ubuntu 20.04" /etc/os-release 2>/dev/null; then
    INSTANCE_ID="instance-1"
elif grep -q "Ubuntu 22.04" /etc/os-release 2>/dev/null; then
    INSTANCE_ID="instance-2"
elif grep -q "Ubuntu 24.04" /etc/os-release 2>/dev/null; then
    INSTANCE_ID="instance-3"
else
    INSTANCE_ID="instance-4"
fi

# Create marker file
echo "INSTANCE_ID=$INSTANCE_ID" > "$PROJECT_DIR/.instance-marker"
echo "SETUP_TIMESTAMP=$(date -Iseconds)" >> "$PROJECT_DIR/.instance-marker"

echo "Instance marker created: $INSTANCE_ID"
echo ""
