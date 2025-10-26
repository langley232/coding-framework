# Cluster Coding Framework

**Portable Multi-Instance AI Coordination Framework for Dynamic Project Initialization**

A production-ready framework for orchestrating multiple Claude Code instances working collaboratively on complex software projects through Git-based message queues, specialized agent delegation, and automated task distribution.

## 🎯 What This Framework Does

This framework transforms how you work with Claude Code by enabling **multiple specialized instances** to collaborate on a single project:

- **Dynamic Instance Allocation**: Automatically determines how many instances needed based on project complexity
- **Intelligent Task Distribution**: Assigns work based on instance specialization (Frontend, Backend, Testing, Infrastructure)
- **Git-Based Coordination**: Uses Git repository as single source of truth for inter-instance communication
- **Zero-Trust Security**: All secrets managed via GCP Secret Manager
- **Agent Enforcement**: Mandates specialized agent usage (GitHub, Exa search, Playwright)
- **LIFO Message Queue**: Disk-optimized message retention (75% space savings)

## 🚀 Quick Start

### Prerequisites
- **WSL2** (Windows Subsystem for Linux) with Ubuntu distributions
- **Claude Code** CLI installed
- **GCP Project** with Secret Manager enabled
- **GitHub Account** with personal access token
- **Node.js 18+**

### 1. Initialize New Project

```bash
# Clone the framework
git clone https://github.com/langley232/cluster-coding-framework.git
cd cluster-coding-framework

# Run initialization wizard
./initialization/init-project.sh
```

The wizard will:
1. **Gather project information** (name, description, type, complexity)
2. **Perform research** using Exa AI search
3. **Generate architectural overview**
4. **Create task list** with priorities
5. **Determine instance count** (2-4 instances based on scope)
6. **Set up Git repository**
7. **Configure agents and MCP servers**
8. **Migrate secrets to GCP**

### 2. Launch Instances

The framework generates one-liner commands for each instance:

```bash
# Instance 1 - Frontend/UI (Ubuntu 20.04)
wsl -d Ubuntu && cd ~/github/your-project && ./setup-instance.sh && claude

# Instance 2 - Backend/Infrastructure (Ubuntu 22.04)
wsl -d Ubuntu-22.04 && cd ~/github/your-project && ./setup-instance.sh && claude

# Instance 3 - Features/Testing (Ubuntu 24.04)
wsl -d Ubuntu-24.04 && cd ~/github/your-project && ./setup-instance.sh && claude

# Instance 4 - Master Supervisor (WSL default)
wsl && cd ~/github/your-project && ./setup-instance.sh && claude
```

### 3. Monitor Progress

The Master Supervisor (Instance 4) monitors all instances every 30 minutes:

```bash
# Supervisor automatically:
- Checks each instance's STATUS
- Identifies blockers
- Resolves conflicts
- Approves PRs
- Reports to user
```

## 📋 Framework Architecture

### 7-Phase Initialization Flow

```
┌─────────────────────────────────────────────────────────────┐
│ Phase 1: User Input Gathering                               │
│ - Project name, description, type (new/refactor/feature)    │
│ - Technology stack, complexity estimate                     │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 2: Research & Discovery (via Exa Agent)               │
│ - Similar projects analysis                                 │
│ - Best practices research                                   │
│ - Technology compatibility checks                           │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 3: Architectural Design                               │
│ - System architecture diagram                               │
│ - Technology stack decisions                                │
│ - Database schema design                                    │
│ - API endpoint definitions                                  │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 4: Task List Generation                               │
│ - Break down into P0/P1/P2 priority tasks                   │
│ - Assign to instance types (Frontend/Backend/etc)           │
│ - Define dependencies and milestones                        │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 5: Instance Allocation                                │
│ Small (1-20 tasks): 2 instances (Frontend + Backend)        │
│ Medium (20-50 tasks): 3 instances (+ Testing)               │
│ Large (50+ tasks): 4 instances (+ Supervisor)               │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 6: Infrastructure Setup                               │
│ - Create Git repository                                     │
│ - Install agents (11 specialized)                           │
│ - Configure MCP servers (14 servers)                        │
│ - Migrate secrets to GCP                                    │
│ - Generate CLAUDE.md with protocols                         │
└─────────────────────────────────────────────────────────────┘
                            ↓
┌─────────────────────────────────────────────────────────────┐
│ Phase 7: Deployment & Monitoring                            │
│ - Launch instances with setup scripts                       │
│ - Initialize message queue coordination                     │
│ - Start 30-minute supervisor monitoring                     │
└─────────────────────────────────────────────────────────────┘
```

### Instance Specialization Matrix

| Instance | Ubuntu Version | Responsibility | Agents | Check Frequency |
|----------|---------------|----------------|--------|-----------------|
| **Instance 1** | 20.04 | Frontend/UI Development | frontend-ui-agent, browser-testing-agent | Every 2 hours |
| **Instance 2** | 22.04 | Backend/Infrastructure | github-agent, workflow-agent, debugger-agent | Every 2 hours |
| **Instance 3** | 24.04 | Features/Testing/Migration | exa-search-agent, firecrawl-agent, code-review-agent | Every 2 hours |
| **Instance 4** | Default | Master Supervisor | All agents (monitoring) | Every 30 minutes |

### Message Queue Protocol

```
project-root/
├── coordination/
│   └── messages/
│       ├── instance-1/        ← Frontend/UI messages
│       │   ├── STATUS-2025-10-26-0900.md
│       │   ├── TASK-LIST.md
│       │   └── BLOCKER-2025-10-26-1100.md (if blocked)
│       ├── instance-2/        ← Backend messages
│       ├── instance-3/        ← Features/Testing messages
│       └── instance-4/        ← Supervisor messages
```

**Message Types & Priority:**
1. **USER-OVERRIDE** (P0) - Immediate action required
2. **BLOCKER** (P1) - Work stopped, needs resolution within 30 min
3. **ARCHITECTURE-CHANGE** (P2) - Review and respond within 4 hours
4. **STATUS** (P3) - Progress updates every 4 hours
5. **TASK-COMPLETE** (P3) - Permanent record, never deleted

### LIFO Retention Policy

**Problem**: Message queues grow at ~48KB/day per instance = 6MB/month

**Solution**: Keep only 3 most recent STATUS messages, archive older

**Savings**: 75% reduction (6MB → 1.5MB per month)

```bash
# Automatic cleanup via cron
0 2 * * * cd ~/project && bash coordination/scripts/cleanup-message-queue.sh
```

## 🔐 Security Features

### GCP Secret Manager Integration

**Zero hardcoded secrets policy:**

```javascript
// ❌ FORBIDDEN
const apiKey = 'sk-abc123...';

// ✅ REQUIRED
const { getSecret } = require('./shared/utils/gcp-secrets');
const apiKey = await getSecret('openai-api-key');
```

**Environment Variable Pattern:**

```bash
# .env.template (committed to Git)
OPENAI_API_KEY=gcp-secret:openai-api-key

# Actual .env (never committed)
OPENAI_API_KEY=sk-abc123...  # Loaded from GCP at runtime
```

**33 Secrets Managed:**
- AI Services (OpenAI, Cerebras, Gemini, SambaNova, ElevenLabs)
- Search (Exa, Firecrawl, Ref)
- Databases (Neo4j, Elasticsearch, SingleStore, SkySQ)
- Payment (Stripe, Plaid)
- OAuth (Azure, Stytch, ARM)
- Developer Tools (GitHub, n8n, Vercel)
- Email (Mailgun)
- Deployment (IONOS FTP)

## 🤖 Mandatory Agent Delegation

**Three Non-Negotiable Rules:**

### 1. Git Operations → @github-agent

```javascript
// ❌ FORBIDDEN
git add .
git commit -m "message"
git push

// ✅ REQUIRED
Task(subagent_type="github-agent", description="Commit and push changes")
```

### 2. Browser Testing → @browser-testing-agent

```javascript
// ❌ FORBIDDEN
mcp__playwright__browser_navigate(...)

// ✅ REQUIRED
Task(subagent_type="browser-testing-agent", description="Test UI interactions")
```

### 3. External Search → @exa-search-agent

```javascript
// ❌ FORBIDDEN
WebSearch("how to fix error")

// ✅ REQUIRED
Task(subagent_type="exa-search-agent", description="Search for error solutions")
```

**Violation Consequences:** Task failure + required re-execution

## 🛠️ Framework Components

### Agents (11 Total)

| Agent | Purpose | Tools |
|-------|---------|-------|
| **github-agent** | Git operations, PR reviews | GitHub MCP |
| **exa-search-agent** | Neural web search, research | Exa MCP |
| **browser-testing-agent** | E2E testing, UI validation | Playwright MCP |
| **firecrawl-scraping-agent** | Web scraping, content extraction | Firecrawl MCP |
| **code-review-agent** | Security analysis, code quality | GitHub, Filesystem |
| **debugger-agent** | Error diagnosis, troubleshooting | All tools |
| **workflow-agent** | n8n automation, integrations | n8n MCP |
| **frontend-ui-agent** | shadcn/ui components | shadcn-ui MCP |
| **documentation-searcher** | Technical docs lookup | Ref MCP |
| **video-content-agent** | YouTube analysis | mcp-youtube |
| **general-purpose** | Fallback for misc tasks | All tools |

### MCP Servers (14 Total)

| Server | Purpose | Configuration |
|--------|---------|---------------|
| **filesystem** | File operations | Local filesystem access |
| **memory** | Context persistence | .claude/mcp-memory |
| **github** | GitHub API integration | Requires PAT token |
| **n8n-mcp** | Workflow automation | n8n API URL + key |
| **playwright** | Browser automation | Headless Chrome |
| **shadcn-ui** | UI component library | NPM package |
| **Ref** | Documentation search | HTTP API with key |
| **mcp-youtube** | Video content processing | NPM package |
| **exa** | Neural web search | API key required |
| **firecrawl-mcp** | Web scraping | API key required |
| **supabase** | Database operations | Project URL + keys |
| **clerk** | User authentication | Custom implementation |
| **elasticsearch** | Full-text search | Cloud endpoint + key |
| **neo4j** | Graph database | AuraDB URI + credentials |

## 📚 Usage Examples

### Example 1: New Product Development

```bash
./initialization/init-project.sh

# Wizard prompts:
Project Name: acme-erp-system
Description: Enterprise Resource Planning system for manufacturing
Type: new-product
Tech Stack: React, Node.js, PostgreSQL, Redis
Complexity: large (estimated 80 tasks)

# Framework creates:
- 4 instances (Frontend, Backend, Testing, Supervisor)
- 80 tasks across 12 epics
- GitHub repository with CI/CD
- Message queue coordination
- All secrets migrated to GCP
```

### Example 2: Legacy Refactoring

```bash
./initialization/init-project.sh

# Wizard prompts:
Project Name: legacy-java-modernization
Description: Migrate Java 8 monolith to microservices
Type: refactoring
Tech Stack: Spring Boot → Node.js microservices
Complexity: medium (estimated 35 tasks)

# Framework creates:
- 3 instances (Backend, Migration, Testing)
- Incremental migration strategy
- Dual-running deployment plan
```

### Example 3: Feature Addition

```bash
./initialization/init-project.sh

# Wizard prompts:
Project Name: add-real-time-chat
Description: Add WebSocket-based chat to existing SaaS
Type: new-feature
Tech Stack: Socket.io, Redis Pub/Sub
Complexity: small (estimated 12 tasks)

# Framework creates:
- 2 instances (Backend, Frontend)
- Feature flag integration
- Incremental rollout plan
```

## 🔄 Coordination Protocol

### Every 2 Hours (Instances 1-3)

```bash
# Auto-triggered actions:
1. git pull (via @github-agent)
2. Check coordination/messages/instance-X/ for new messages
3. Read USER-OVERRIDE, BLOCKER, ARCHITECTURE-CHANGE
4. Continue assigned work
```

### Every 4 Hours (All Instances)

```bash
# Post STATUS update:
coordination/messages/instance-X/STATUS-YYYY-MM-DD-HHMM.md

**Current Task:** TASK-015 Dashboard Implementation
**Progress:** 70% complete (API integration done)
**Blockers:** None
**Next:** Complete chart visualizations
**ETA:** 2 hours
**Last Message Checked:** 2025-10-26 14:00
```

### Every 30 Minutes (Supervisor Only)

```bash
# Master Supervisor monitoring cycle:
1. Pull latest from all branches
2. Check Instance 1, 2, 3 STATUS messages
3. Identify blockers or conflicts
4. Review CI/CD pipeline health
5. Auto-approve passing PRs
6. Generate comprehensive status report
7. Report to user
```

## 📖 File Structure

```
cluster-coding-framework/
├── README.md                          ← You are here
├── initialization/
│   ├── init-project.sh               ← Main wizard
│   ├── gather-user-input.sh          ← Phase 1
│   ├── research-phase.sh             ← Phase 2 (uses Exa)
│   ├── generate-architecture.sh      ← Phase 3
│   ├── create-task-list.sh           ← Phase 4
│   ├── allocate-instances.sh         ← Phase 5
│   └── setup-infrastructure.sh       ← Phase 6
├── templates/
│   ├── coordination/
│   │   ├── CLAUDE.md.template        ← Project instructions template
│   │   ├── CONSTITUTION.md.template  ← Governance template
│   │   ├── QUICK-START.md.template   ← Setup instructions
│   │   └── message-templates/
│   │       ├── STATUS.md
│   │       ├── BLOCKER.md
│   │       ├── USER-OVERRIDE.md
│   │       └── TASK-COMPLETE.md
│   ├── agents/                       ← 11 agent .md files
│   ├── config/
│   │   ├── mcp-servers.json.template
│   │   └── .env.template
│   └── scripts/
│       ├── setup-instance.sh         ← Per-instance setup
│       ├── cleanup-message-queue.sh  ← LIFO retention
│       ├── migrate-secrets-to-gcp.sh
│       └── test-secrets.js
├── docs/
│   ├── MULTI-INSTANCE-PROTOCOL.md    ← Full coordination guide
│   ├── AGENT-USAGE-PROTOCOL.md       ← Mandatory delegation rules
│   ├── MESSAGE-QUEUE-RETENTION-POLICY.md
│   └── TROUBLESHOOTING.md
├── examples/
│   ├── new-product-saas/
│   ├── legacy-refactoring/
│   └── feature-addition/
└── shared/
    └── utils/
        └── gcp-secrets.js            ← Secret Manager helper
```

## 🎓 Best Practices

### 1. Project Initialization

- **Be specific** in project description (helps research phase)
- **Estimate accurately** (determines instance count)
- **Review architecture** before proceeding (Phase 3)

### 2. Instance Management

- **One task at a time** per instance (no multitasking)
- **Check messages frequently** (every 2 hours minimum)
- **Post STATUS regularly** (every 4 hours)

### 3. Message Queue Hygiene

- **Keep STATUS concise** (4-5KB max)
- **Archive completed tasks** after 30 days
- **Run cleanup script** daily (via cron)

### 4. Security

- **Never commit .env files** (use .env.template)
- **All secrets via GCP** (no hardcoded keys)
- **Review code for leaks** (use @code-review-agent)

### 5. Agent Delegation

- **No git commands directly** (use @github-agent)
- **No Playwright tools directly** (use @browser-testing-agent)
- **No WebSearch directly** (use @exa-search-agent)

## 🐛 Troubleshooting

### Issue: Agent not found in instance

**Solution:**
```bash
cd ~/your-project
./setup-instance.sh  # Re-run setup
claude /agents      # Verify installation
```

### Issue: Git authentication failed

**Solution:**
```bash
git remote set-url origin https://TOKEN@github.com/user/repo.git
```

### Issue: CLAUDE.md file too large (>40KB)

**Solution:** Extract protocols to separate docs/ files

### Issue: Message queue growing too fast

**Solution:**
```bash
bash coordination/scripts/cleanup-message-queue.sh
# Then add to cron for daily cleanup
```

## 📊 Performance Metrics (Based on Production Use)

**AtlasWeb-Mini Project (Reference Implementation):**
- **Duration:** 3 weeks (Oct 6 - Oct 26, 2025)
- **Instances:** 4 (Frontend, Backend, Features, Supervisor)
- **Tasks Completed:** 31 major tasks
- **Commits:** 100+ across all instances
- **Disk Savings:** 75% with LIFO retention
- **Security:** 33 secrets migrated to GCP (zero hardcoded)
- **Agent Violations:** 0 (100% compliance)

## 🤝 Contributing

This framework is open-source and portable. Contributions welcome!

1. Fork the repository
2. Create feature branch
3. Test with real project
4. Submit PR with example

## 📄 License

MIT License - use freely for any project type

## 🔗 Resources

- [GCP Secret Manager Setup](https://cloud.google.com/secret-manager/docs/quickstart)
- [Claude Code Documentation](https://docs.claude.com/code)
- [WSL2 Installation](https://learn.microsoft.com/windows/wsl/install)
- [GitHub Personal Access Tokens](https://docs.github.com/authentication/keeping-your-account-and-data-secure/managing-your-personal-access-tokens)

## 💬 Support

- **Issues:** [GitHub Issues](https://github.com/langley232/cluster-coding-framework/issues)
- **Discussions:** [GitHub Discussions](https://github.com/langley232/cluster-coding-framework/discussions)

---

**Built with ❤️ using Claude Code**

*Framework extracted from AtlasWeb-Mini production deployment (Oct 2025)*
