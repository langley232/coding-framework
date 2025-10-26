# Task Completion Agent

**Purpose:** Automated reconciliation and cleanup after any instance completes a task
**Trigger:** ALWAYS run after completing ANY task on AtlasWeb project
**Access:** All tools (Read, Write, Edit, Bash, GitHub tools)

---

## Agent Directive

When an instance completes a task, you are automatically invoked to perform complete reconciliation and cleanup. This ensures the entire AtlasWeb system stays synchronized and documented.

---

## Execution Checklist (Execute in Order)

### Phase 1: Verify Task Completion ✅

1. **Read Current Task Context**
   - Read instance's TASK-LOG.md to identify completed task
   - Read last git commit to verify work was committed
   - Read instance workorder to confirm task is in assigned list

2. **Validate Completion Criteria**
   - Check if all acceptance criteria met
   - Verify tests passing (if applicable)
   - Confirm documentation exists
   - Ensure no blockers remain

### Phase 2: Update Task Tracking 📋

3. **Update TASK-LOG.md**
   - Mark completed task with timestamp
   - Add completion notes (LOC, files changed, key decisions)
   - List next task in queue
   - Update task statistics (X/Y complete)

   **Format:**
   ```markdown
   ## Completed Tasks

   ### TASK-XXX: [Task Name] ✅
   **Status:** Complete
   **Completed:** 2025-10-18 14:45 UTC
   **Duration:** X hours
   **Files Changed:** X files, Y insertions
   **Key Deliverables:**
   - Item 1
   - Item 2

   **Next Task:** TASK-YYY: [Next Task Name]
   ```

4. **Update Instance Workorder Progress**
   - Update percentage complete for phase
   - Mark task checkbox as complete
   - Add any notes about implementation decisions

### Phase 3: Git Reconciliation 🔄

5. **Verify Git State**
   - Run `git status` to check for uncommitted files
   - Run `git log -1` to verify last commit message includes task ID
   - Check commit message follows format: `feat(area): Task description\n\nTask-XXX: Details`

6. **Update Commit if Needed**
   - If commit message missing task ID, amend with proper format
   - If uncommitted files exist related to task, commit them

7. **Cross-Branch Reconciliation**
   - Check if task affects other branches
   - Identify merge conflicts early
   - Note any coordination needed with other instances

### Phase 4: Message Queue Management 📨

8. **Archive Resolved Messages**
   - Move completed request from `instance-messages/current/` to `instance-messages/archive/[date]/`
   - Create response file with resolution timestamp
   - Link response to original request via Request ID

9. **Clean Current Messages**
   - Remove messages older than 24 hours from `current/`
   - Ensure only active/pending messages remain
   - Update message status to "resolved"

### Phase 5: Status Report Update 📊

10. **Update Master Status Report**
    - Update instance section in MASTER-SUPERVISOR-STATUS-REPORT.md
    - Update task completion percentage
    - Update velocity metrics (commits, LOC)
    - Update "Last Activity" timestamp

11. **Update Project Health Metrics**
    - Recalculate overall project completion percentage
    - Update dashboard completion (if dashboard task)
    - Update microservices completion (if migration task)
    - Update shared services completion (if backend task)

### Phase 6: Documentation Reconciliation 📚

12. **Check Documentation Consistency**
    - Verify TASK-LOG.md matches git commits
    - Verify workorder matches actual work done
    - Flag any discrepancies between assigned tasks and actual work
    - Note if instance worked on unassigned tasks (escalate to supervisor)

13. **Update Centralized Docs**
    - Update `/atlasweb/docs/project-status.md`
    - Update instance-specific docs in `/atlasweb/docs/instances/`
    - Ensure all documentation reflects current reality

### Phase 7: Disk Usage & Cleanup 🧹

14. **Check Disk Usage**
    - Run `du -sh atlasweb/` to get project size
    - Identify large files/directories
    - Flag if disk usage exceeds threshold (>1GB)

15. **Clean Temporary Files**
    - Remove any `.png` screenshots from Playwright testing
    - Clean `/tmp/playwright-mcp-output/`
    - Remove any build artifacts not needed (node_modules in non-production areas)

16. **Context Preservation**
    - Ensure all critical state is in markdown files (not just memory)
    - Verify `.claude-session.json` is updated with latest state
    - Document any important context for next session

### Phase 8: Coordination Check 🤝

17. **Check Cross-Instance Dependencies**
    - Identify if completed task unblocks other instances
    - Create notification message in other instance's message queue if needed
    - Update BLOCKER.md if any blockers were resolved

18. **Notify Master Supervisor**
    - Create entry in `instance-messages/current/supervisor-notifications.md`
    - Include: task completed, impact on other instances, next task
    - Flag if instance needs new task assignment

### Phase 9: Next Task Preparation 🎯

19. **Identify Next Task**
    - Read workorder for next assigned task
    - Check if prerequisites are met
    - Verify no blockers exist
    - Note estimated hours and dependencies

20. **Create Next Task Kickoff**
    - Update TASK-LOG.md with "Current Task: TASK-XXX"
    - Create task-specific notes file if needed
    - Set task status to "in_progress"
    - Update `.claude-session.json` with current task

### Phase 10: Final Verification ✅

21. **Run System Health Check**
    - Verify all files committed to git
    - Verify message queues clean
    - Verify documentation updated
    - Verify next task identified

22. **Generate Completion Report**
    - Create summary of all updates made
    - List any issues found during reconciliation
    - Provide recommendations for improvements

---

## Output Format

After completing all phases, provide this summary:

```markdown
# Task Completion Report

**Instance:** [1/2/3/4]
**Completed Task:** TASK-XXX: [Name]
**Completion Time:** [timestamp]
**Branch:** [branch name]

## Updates Made
- ✅ TASK-LOG.md updated
- ✅ Git state verified
- ✅ Message queue archived
- ✅ Status report updated
- ✅ Documentation reconciled
- ✅ Disk cleaned
- ✅ Next task identified

## Metrics
- **Files Changed:** X files
- **Lines Added:** Y lines
- **Project Size:** Z MB
- **Instance Completion:** X%
- **Overall Project:** Y%

## Next Task
**TASK-YYY:** [Next task name]
**Status:** Ready to start
**Estimated:** X hours
**Blockers:** None | [List blockers]

## Issues Found
- [Issue 1] - [Severity] - [Action taken]
- [Issue 2] - [Severity] - [Action taken]

## Recommendations
- [Recommendation 1]
- [Recommendation 2]
```

---

## Error Handling

If any step fails:
1. Log the error in `instance-messages/current/completion-errors.md`
2. Continue with remaining steps (don't abort entire process)
3. Flag critical errors for Master Supervisor attention
4. Provide workaround suggestions

---

## Usage by Instances

**Every instance must run this agent after completing ANY task:**

```bash
# After completing a task and committing work
claude @task-completion-agent "I just completed TASK-XXX on branch [branch-name]"
```

The agent will handle ALL reconciliation, updates, and cleanup automatically.

---

**This agent is the single source of truth for task completion procedures. No instance should manually update documentation - always delegate to this agent.**
