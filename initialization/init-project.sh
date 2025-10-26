#!/bin/bash
# Cluster Coding Framework - Project Initialization Wizard
# 7-Phase Dynamic Project Setup
#
# Usage: ./init-project.sh
#
# This script guides you through creating a multi-instance coordination
# framework for your project, including research, architecture, and
# automated instance allocation.

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

FRAMEWORK_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && cd .. && pwd )"
TIMESTAMP=$(date +%Y-%m-%d-%H%M)

echo -e "${BLUE}"
cat << "EOF"
╔═══════════════════════════════════════════════════════════════╗
║   CLUSTER CODING FRAMEWORK - Project Initialization          ║
║   Multi-Instance AI Coordination for Complex Development      ║
╚═══════════════════════════════════════════════════════════════╝
EOF
echo -e "${NC}"

echo "This wizard will guide you through 7 phases:"
echo ""
echo "  Phase 1: User Input Gathering"
echo "  Phase 2: Research & Discovery (Exa AI)"
echo "  Phase 3: Architectural Design"
echo "  Phase 4: Task List Generation"
echo "  Phase 5: Instance Allocation"
echo "  Phase 6: Infrastructure Setup"
echo "  Phase 7: Deployment & Launch"
echo ""
read -p "Press Enter to begin..."

# ============================================================================
# PHASE 1: User Input Gathering
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 1: User Input Gathering ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/gather-user-input.sh"

# Creates: .init-config.json with all user inputs

# ============================================================================
# PHASE 2: Research & Discovery
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 2: Research & Discovery (Exa AI) ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/research-phase.sh"

# Creates: research-report-$TIMESTAMP.md

# ============================================================================
# PHASE 3: Architectural Design
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 3: Architectural Design ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/generate-architecture.sh"

# Creates: architecture-$TIMESTAMP.md

# ============================================================================
# PHASE 4: Task List Generation
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 4: Task List Generation ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/create-task-list.sh"

# Creates: task-list-master-$TIMESTAMP.md

# ============================================================================
# PHASE 5: Instance Allocation
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 5: Instance Allocation ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/allocate-instances.sh"

# Creates: instance-allocation-$TIMESTAMP.md

# ============================================================================
# PHASE 6: Infrastructure Setup
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 6: Infrastructure Setup ═══${NC}\n"

source "$FRAMEWORK_DIR/initialization/setup-infrastructure.sh"

# Creates complete project structure with all files

# ============================================================================
# PHASE 7: Deployment & Launch
# ============================================================================

echo -e "\n${GREEN}═══ PHASE 7: Deployment & Launch ═══${NC}\n"

echo "🎉 Project initialization complete!"
echo ""
echo "Your multi-instance coordination framework has been set up:"
echo ""

# Read project config
PROJECT_NAME=$(jq -r '.project_name' .init-config.json)
PROJECT_DIR=$(jq -r '.project_directory' .init-config.json)
INSTANCE_COUNT=$(jq -r '.instance_count' .init-config.json)
GITHUB_REPO=$(jq -r '.github_repo' .init-config.json)

echo -e "${BLUE}Project:${NC} $PROJECT_NAME"
echo -e "${BLUE}Location:${NC} $PROJECT_DIR"
echo -e "${BLUE}Instances:${NC} $INSTANCE_COUNT"
echo -e "${BLUE}GitHub:${NC} $GITHUB_REPO"
echo ""

# Display instance launch commands
echo -e "${YELLOW}Next Steps:${NC}"
echo ""
echo "1. Review the generated files in: $PROJECT_DIR"
echo ""
echo "2. Launch instances using these commands:"
echo ""

for i in $(seq 1 $INSTANCE_COUNT); do
    INSTANCE_ROLE=$(jq -r ".instances.instance_$i.role" .init-config.json)
    UBUNTU_VERSION=$(jq -r ".instances.instance_$i.ubuntu_version" .init-config.json)
    WSL_DIST=$(jq -r ".instances.instance_$i.wsl_dist" .init-config.json)

    echo -e "${GREEN}Instance $i - $INSTANCE_ROLE:${NC}"
    echo "wsl -d $WSL_DIST && cd $PROJECT_DIR && ./setup-instance.sh && claude"
    echo ""
done

echo ""
echo "3. Monitor progress via Master Supervisor (if allocated)"
echo ""
echo "4. Check message queues in: coordination/messages/instance-*/"
echo ""

echo -e "${GREEN}✅ Initialization Complete!${NC}"
echo ""
echo "Documentation available in:"
echo "  - QUICK-START.md       (instance activation guide)"
echo "  - CLAUDE.md            (project instructions)"
echo "  - CONSTITUTION.md      (governance rules)"
echo "  - docs/                (protocols and guides)"
echo ""

# Save initialization summary
cat > "$PROJECT_DIR/initialization-summary.txt" << SUMMARY
Cluster Coding Framework - Initialization Summary
==================================================

Date: $(date)
Framework Version: 1.0.0

Project Details:
- Name: $PROJECT_NAME
- Type: $(jq -r '.project_type' .init-config.json)
- Tech Stack: $(jq -r '.tech_stack' .init-config.json)
- Instances: $INSTANCE_COUNT

Instance Allocation:
$(jq -r '.instances | to_entries[] | "Instance \(.key | ltrimstr("instance_")): \(.value.role) (\(.value.ubuntu_version))"' .init-config.json)

Task Summary:
- Total Tasks: $(jq -r '.task_summary.total' .init-config.json)
- P0 (Critical): $(jq -r '.task_summary.p0' .init-config.json)
- P1 (High): $(jq -r '.task_summary.p1' .init-config.json)
- P2 (Medium): $(jq -r '.task_summary.p2' .init-config.json)
- P3 (Low): $(jq -r '.task_summary.p3' .init-config.json)

GitHub Repository: $GITHUB_REPO

GCP Secret Manager Project: $(jq -r '.gcp_project' .init-config.json)

Next Steps:
1. Launch instances using commands above
2. Check coordination/messages/ for inter-instance communication
3. Monitor progress every 2-4 hours
4. Use @github-agent for all git operations
5. Use @exa-search-agent for all external searches
6. Use @browser-testing-agent for all Playwright operations

Generated by: Cluster Coding Framework
Repository: https://github.com/langley232/cluster-coding-framework
SUMMARY

echo "Initialization summary saved to: $PROJECT_DIR/initialization-summary.txt"
echo ""
echo -e "${BLUE}Happy Coding! 🚀${NC}"
