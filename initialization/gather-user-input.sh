#!/bin/bash
# Phase 1: User Input Gathering
# Collects all necessary information to initialize the project

echo "📋 Gathering Project Information..."
echo ""

# Project Name
echo -e "${BLUE}Project Name:${NC}"
echo "Enter a short, lowercase, hyphenated name (e.g., acme-erp-system)"
read -p "→ " PROJECT_NAME

# Validate project name
if [[ ! $PROJECT_NAME =~ ^[a-z0-9-]+$ ]]; then
    echo -e "${RED}Error: Project name must be lowercase, alphanumeric, with hyphens only${NC}"
    exit 1
fi

# Project Description
echo ""
echo -e "${BLUE}Project Description:${NC}"
echo "Brief description of what this project does (1-2 sentences)"
read -p "→ " PROJECT_DESCRIPTION

# Project Type
echo ""
echo -e "${BLUE}Project Type:${NC}"
echo "1) new-product       (Building from scratch)"
echo "2) refactoring       (Modernizing existing codebase)"
echo "3) new-feature       (Adding to existing product)"
read -p "→ Select (1-3): " PROJECT_TYPE_CHOICE

case $PROJECT_TYPE_CHOICE in
    1) PROJECT_TYPE="new-product" ;;
    2) PROJECT_TYPE="refactoring" ;;
    3) PROJECT_TYPE="new-feature" ;;
    *) echo -e "${RED}Invalid choice${NC}"; exit 1 ;;
esac

# Technology Stack
echo ""
echo -e "${BLUE}Technology Stack:${NC}"
echo "List the main technologies (comma-separated)"
echo "Examples: React, Node.js, PostgreSQL, Redis"
read -p "→ " TECH_STACK

# Complexity Estimate
echo ""
echo -e "${BLUE}Project Complexity:${NC}"
echo "1) small      (1-20 tasks, 2-4 weeks)"
echo "2) medium     (20-50 tasks, 1-3 months)"
echo "3) large      (50+ tasks, 3+ months)"
read -p "→ Select (1-3): " COMPLEXITY_CHOICE

case $COMPLEXITY_CHOICE in
    1) COMPLEXITY="small"; ESTIMATED_TASKS=15 ;;
    2) COMPLEXITY="medium"; ESTIMATED_TASKS=35 ;;
    3) COMPLEXITY="large"; ESTIMATED_TASKS=75 ;;
    *) echo -e "${RED}Invalid choice${NC}"; exit 1 ;;
esac

# Project Directory
echo ""
echo -e "${BLUE}Project Directory:${NC}"
DEFAULT_DIR="$HOME/github/$PROJECT_NAME"
echo "Where should the project be created? (default: $DEFAULT_DIR)"
read -p "→ " PROJECT_DIR
PROJECT_DIR=${PROJECT_DIR:-$DEFAULT_DIR}

# Create directory if it doesn't exist
mkdir -p "$PROJECT_DIR"

# GitHub Organization/User
echo ""
echo -e "${BLUE}GitHub Account:${NC}"
echo "Your GitHub username or organization"
read -p "→ " GITHUB_ORG

GITHUB_REPO="https://github.com/$GITHUB_ORG/$PROJECT_NAME"

# GCP Project for Secret Manager
echo ""
echo -e "${BLUE}GCP Project ID:${NC}"
echo "Google Cloud Project for Secret Manager"
echo "(Create one at: https://console.cloud.google.com)"
read -p "→ " GCP_PROJECT

# Instance Configuration (will be determined in Phase 5, but gather preferences)
echo ""
echo -e "${BLUE}Instance Preferences:${NC}"
echo "Do you have WSL with multiple Ubuntu distributions?"
echo "(Ubuntu 20.04, 22.04, 24.04 for isolation)"
read -p "→ (y/n): " HAS_MULTIPLE_WSL

# Save all inputs to JSON config
cat > .init-config.json << CONFIG
{
  "project_name": "$PROJECT_NAME",
  "project_description": "$PROJECT_DESCRIPTION",
  "project_type": "$PROJECT_TYPE",
  "tech_stack": "$TECH_STACK",
  "complexity": "$COMPLEXITY",
  "estimated_tasks": $ESTIMATED_TASKS,
  "project_directory": "$PROJECT_DIR",
  "github_org": "$GITHUB_ORG",
  "github_repo": "$GITHUB_REPO",
  "gcp_project": "$GCP_PROJECT",
  "has_multiple_wsl": "$HAS_MULTIPLE_WSL",
  "init_timestamp": "$(date -Iseconds)",
  "framework_version": "1.0.0"
}
CONFIG

echo ""
echo -e "${GREEN}✓ User input collected and saved to .init-config.json${NC}"
echo ""

# Display summary
echo "Summary:"
echo "  Project: $PROJECT_NAME"
echo "  Type: $PROJECT_TYPE"
echo "  Tech: $TECH_STACK"
echo "  Complexity: $COMPLEXITY (~$ESTIMATED_TASKS tasks)"
echo "  Location: $PROJECT_DIR"
echo "  GitHub: $GITHUB_REPO"
echo ""
