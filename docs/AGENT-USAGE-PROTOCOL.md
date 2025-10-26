# Agent Usage Protocol - Mandatory Delegation Rules

**🚨 CRITICAL: ALL instances MUST follow these rules - NO EXCEPTIONS**

---

## Mandatory Agent Delegation

### 1. Git & GitHub Operations → @github-agent

**ALL git commands must be delegated to github-agent:**

❌ **FORBIDDEN:**
```bash
git add .
git commit -m "message"
git push
git pull
git status
git merge
```

✅ **REQUIRED:**
```javascript
Task(subagent_type="github-agent", description="Commit and push changes")
Task(subagent_type="github-agent", description="Pull latest from remote")
Task(subagent_type="github-agent", description="Create new branch for feature")
```

**Covers:** commits, pushes, pulls, merges, branches, PRs, repository management

---

### 2. Browser Automation & Testing → @browser-testing-agent

**ALL Playwright operations must be delegated to browser-testing-agent:**

❌ **FORBIDDEN:**
```javascript
mcp__playwright__browser_navigate(...)
mcp__playwright__browser_click(...)
mcp__playwright__browser_snapshot(...)
```

✅ **REQUIRED:**
```javascript
Task(subagent_type="browser-testing-agent", description="Navigate to URL and test UI")
Task(subagent_type="browser-testing-agent", description="Click button and verify response")
Task(subagent_type="browser-testing-agent", description="Take screenshot for documentation")
```

**Covers:** E2E testing, UI validation, browser automation, screenshots, web scraping

---

### 3. External Search & Research → @exa-search-agent

**ALL external searches must be delegated to exa-search-agent:**

❌ **FORBIDDEN:**
```javascript
WebSearch("how to fix error")
WebFetch(url) // for research
```

✅ **REQUIRED:**
```javascript
Task(subagent_type="exa-search-agent", description="Search for error fix solutions")
Task(subagent_type="exa-search-agent", description="Research React 19 best practices")
Task(subagent_type="exa-search-agent", description="Find documentation for Next.js 14")
```

**Covers:** web research, bug fixes, documentation, papers, news, LinkedIn, external information

---

## Other Specialized Agents

Use these agents when appropriate:

- **@firecrawl-scraping-agent** - Web scraping & content extraction (after Exa finds URLs)
- **@documentation-searcher** - Technical documentation lookup, framework references
- **@code-review-agent** - Security analysis, performance reviews
- **@debugger-agent** - Error diagnosis, troubleshooting
- **@workflow-agent** - n8n automation, business process integration
- **@frontend-ui-agent** - ONLY when explicitly requested for shadcn/ui
- **@video-content-agent** - YouTube analysis, educational content

---

## Consequences of Violations

**Violations of this protocol will result in:**
- ⚠️ Task failure
- ⚠️ Required re-execution
- ⚠️ Loss of coordination context
- ⚠️ Potential conflicts with other instances

**NO EXCEPTIONS** - These rules apply to ALL instances (1, 2, 3, 4) at ALL times.
