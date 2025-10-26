#!/bin/bash
# Phase 6: Infrastructure Setup
# Creates project structure, agents, MCP servers, CLAUDE.md, CONSTITUTION.md

echo "🔧 Setting up project infrastructure..."

# Load config
PROJECT_NAME=$(jq -r '.project_name' .init-config.json)
PROJECT_DIR=$(jq -r '.project_directory' .init-config.json)
GITHUB_ORG=$(jq -r '.github_org' .init-config.json)
GCP_PROJECT=$(jq -r '.gcp_project' .init-config.json)
INSTANCE_COUNT=$(jq -r '.instance_count' .init-config.json)

cd "$PROJECT_DIR"

# Create directory structure
mkdir -p coordination/messages/{instance-1,instance-2,instance-3,instance-4}
mkdir -p agents config shared/utils docs

# Copy agents from framework
echo "📋 Installing agents..."
cp "$FRAMEWORK_DIR/templates/agents/"*.md agents/

# Create MCP server config
echo "🔌 Configuring MCP servers..."
cat > config/mcp-servers.json << 'MCP'
{
  "mcpServers": {
    "filesystem": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-filesystem", "."] },
    "github": { "command": "npx", "args": ["-y", "@modelcontextprotocol/server-github"], "env": { "GITHUB_PERSONAL_ACCESS_TOKEN": "${GITHUB_PERSONAL_ACCESS_TOKEN}" } },
    "exa": { "command": "npx", "args": ["-y", "exa-mcp-server"], "env": { "EXA_API_KEY": "${EXA_API_KEY}" } },
    "playwright": { "command": "npx", "args": ["-y", "@playwright/mcp"] }
  }
}
MCP

# Generate CLAUDE.md from template
echo "📄 Generating CLAUDE.md..."
sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    -e "s/{{GCP_PROJECT_ID}}/$GCP_PROJECT/g" \
    "$FRAMEWORK_DIR/templates/coordination/CLAUDE.md.template" > CLAUDE.md

# Generate CONSTITUTION.md from template
echo "📜 Generating CONSTITUTION.md..."
sed -e "s/{{PROJECT_NAME}}/$PROJECT_NAME/g" \
    -e "s/{{GCP_PROJECT_ID}}/$GCP_PROJECT/g" \
    "$FRAMEWORK_DIR/templates/coordination/CONSTITUTION.md.template" > CONSTITUTION.md

# Copy GCP secrets utility
cp "$FRAMEWORK_DIR/templates/shared/utils/gcp-secrets.js" shared/utils/

# Create package.json
cat > package.json << PKG
{
  "name": "$PROJECT_NAME",
  "version": "1.0.0",
  "dependencies": {
    "@google-cloud/secret-manager": "^5.0.0"
  }
}
PKG

# Create .env.template
cat > .env.template << ENV
GOOGLE_CLOUD_PROJECT=$GCP_PROJECT
GITHUB_PERSONAL_ACCESS_TOKEN=gcp-secret:github-pat
EXA_API_KEY=gcp-secret:exa-api-key
ENV

# Copy setup script
cp "$FRAMEWORK_DIR/templates/scripts/setup-instance.sh" ./

echo "✅ Infrastructure setup complete!"
