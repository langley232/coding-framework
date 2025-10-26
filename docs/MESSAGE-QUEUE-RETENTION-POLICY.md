# Message Queue Retention Policy - LIFO Cleanup Strategy

**Objective:** Keep message queues lean while preserving critical coordination history

**Current Usage:** ~144KB across 13 files (will grow rapidly)

**Target:** <100KB per instance, <400KB total

---

## Retention Strategy: LIFO with Smart Archival

### Principle: Last In, First Out (LIFO)

**Keep Most Recent, Archive Oldest**

- Most recent messages = most relevant for current work
- Older messages = historical context (can be archived)
- Task completion files = permanent record (never delete)

---

## Retention Rules by Message Type

### 1. STATUS Messages (Keep Last 3 Only)

**Current Growth:** 4-8KB per STATUS, posted every 4 hours = **48KB/day per instance**

**Rule:** Keep only the 3 most recent STATUS messages per instance

```bash
# Example lifecycle for Instance 1 STATUS messages:
STATUS-2025-10-26-0900.md  ← Keep (most recent)
STATUS-2025-10-26-1300.md  ← Keep (recent)
STATUS-2025-10-26-1700.md  ← Keep (recent)
STATUS-2025-10-26-2100.md  ← Archive (older)
STATUS-2025-10-27-0100.md  ← Archive (older)
```

**Cleanup Frequency:** Daily

**Disk Savings:** ~32KB per instance per day

---

### 2. BLOCKER Messages (Archive After Resolution)

**Rule:** Once BLOCKER is resolved, move to archive immediately

```bash
# Active BLOCKER
BLOCKER-2025-10-26-0110.md  ← Active (keep in queue)

# After resolution STATUS confirms fix
BLOCKER-2025-10-26-0110.md  ← Move to archive
```

**Cleanup Trigger:** When next STATUS shows "Blockers: None"

---

### 3. USER-OVERRIDE Messages (Keep for 48 Hours)

**Rule:** After 48 hours or task completion, move to archive

```bash
USER-OVERRIDE-2025-10-26-0205.md  ← Active (keep 48h)
# After 48h or TASK-010 complete
USER-OVERRIDE-2025-10-26-0205.md  ← Archive
```

**Cleanup Frequency:** Every 48 hours

---

### 4. TASK-COMPLETE Messages (NEVER DELETE)

**Rule:** Permanent record, but compress/summarize

```bash
# Original (9.3KB)
task-031-complete-2025-10-26-0222.md

# Compressed version (2-3KB) - keep essential info only
task-031-complete-2025-10-26-0222.md (compressed)
```

**Keep:** Task ID, timestamp, summary, key deliverables, deployment URLs

**Remove:** Verbose logs, detailed step-by-step, duplicate information

---

### 5. TASK-LIST.md (Keep Updated, Remove Completed)

**Current Size:** 11-15KB per instance

**Rule:** Remove completed tasks, keep only active + upcoming

```markdown
# Before cleanup (15KB)
- ✅ TASK-001: OAuth (COMPLETED)
- ✅ TASK-002: UI Setup (COMPLETED)
- 🔄 TASK-003: Dashboard (IN PROGRESS)
- ⏳ TASK-004: API Gateway (PENDING)
...40 more tasks

# After cleanup (8KB)
## Completed (See task-complete files for details)
- ✅ TASK-001, TASK-002

## Active
- 🔄 TASK-003: Dashboard (IN PROGRESS)

## Upcoming (Next 5 only)
- ⏳ TASK-004: API Gateway
- ⏳ TASK-005: Auth Backend
...
```

**Cleanup Frequency:** Weekly

**Disk Savings:** ~7KB per instance

---

### 6. WELCOME/ONBOARDING Messages (Archive After 7 Days)

**Rule:** Keep for 1 week, then archive

```bash
WELCOME-INSTANCE-1-2025-10-26-0900.md  ← Keep for 7 days
# After 7 days
WELCOME-INSTANCE-1-2025-10-26-0900.md  ← Archive
```

---

## Archive Structure

```
coordination/
├── messages/
│   ├── instance-1/          ← Active (lean, <30KB)
│   ├── instance-2/          ← Active (lean, <30KB)
│   ├── instance-3/          ← Active (lean, <30KB)
│   ├── instance-4/          ← Active (lean, <30KB)
│   └── archive/             ← Historical (compressed)
│       ├── 2025-10/
│       │   ├── instance-1-october.md     ← Monthly digest
│       │   ├── instance-2-october.md
│       │   ├── instance-3-october.md
│       │   └── instance-4-october.md
│       └── task-completions/
│           ├── task-030-perplexity.md
│           └── task-031-research.md
└── completed/               ← Permanent records
    └── task-summaries.md    ← One-line summaries
```

---

## Automated Cleanup Script

**Location:** `coordination/scripts/cleanup-message-queue.sh`

```bash
#!/bin/bash
# Message Queue Cleanup - LIFO Retention
# Run daily via cron or manually

COORD_DIR="coordination/messages"
ARCHIVE_DIR="coordination/archive/$(date +%Y-%m)"

# Create archive directory
mkdir -p "$ARCHIVE_DIR"

echo "🧹 Message Queue Cleanup - LIFO Retention"
echo "========================================"

# For each instance
for instance in 1 2 3 4; do
    INSTANCE_DIR="$COORD_DIR/instance-$instance"

    echo ""
    echo "Instance $instance:"

    # 1. Keep only 3 most recent STATUS messages
    echo "  - Archiving old STATUS messages..."
    ls -t "$INSTANCE_DIR"/STATUS-*.md 2>/dev/null | tail -n +4 | while read file; do
        mv "$file" "$ARCHIVE_DIR/"
        echo "    ✓ Archived: $(basename $file)"
    done

    # 2. Archive resolved BLOCKERs
    echo "  - Checking for resolved BLOCKERs..."
    if [ -f "$INSTANCE_DIR"/BLOCKER-*.md ]; then
        # Check if latest STATUS shows no blockers
        latest_status=$(ls -t "$INSTANCE_DIR"/STATUS-*.md 2>/dev/null | head -1)
        if grep -q "Blockers: None" "$latest_status" 2>/dev/null; then
            mv "$INSTANCE_DIR"/BLOCKER-*.md "$ARCHIVE_DIR/" 2>/dev/null
            echo "    ✓ Archived resolved BLOCKERs"
        fi
    fi

    # 3. Archive USER-OVERRIDEs older than 48 hours
    echo "  - Archiving old USER-OVERRIDE messages..."
    find "$INSTANCE_DIR" -name "USER-OVERRIDE-*.md" -type f -mtime +2 -exec mv {} "$ARCHIVE_DIR/" \;

    # 4. Archive WELCOME messages older than 7 days
    echo "  - Archiving old WELCOME messages..."
    find "$INSTANCE_DIR" -name "WELCOME-*.md" -type f -mtime +7 -exec mv {} "$ARCHIVE_DIR/" \;

    # Report savings
    current_size=$(du -sh "$INSTANCE_DIR" | cut -f1)
    echo "  Current size: $current_size"
done

echo ""
echo "✅ Cleanup complete!"
echo "📊 Archive location: $ARCHIVE_DIR"
echo "💾 Run 'du -sh coordination/messages/*' to verify savings"
```

---

## Monthly Digest Creation

**Script:** `coordination/scripts/create-monthly-digest.sh`

```bash
#!/bin/bash
# Create compressed monthly digest from archive

MONTH=$(date +%Y-%m)
ARCHIVE_DIR="coordination/archive/$MONTH"

for instance in 1 2 3 4; do
    DIGEST_FILE="$ARCHIVE_DIR/instance-$instance-digest.md"

    echo "# Instance $instance - $MONTH Digest" > "$DIGEST_FILE"
    echo "" >> "$DIGEST_FILE"

    # Extract key information from all archived files
    find "$ARCHIVE_DIR" -name "*instance-$instance*" -type f | while read file; do
        # Extract timestamp, type, and summary
        echo "## $(basename $file)" >> "$DIGEST_FILE"
        head -10 "$file" | grep -E "^(\*\*|##)" >> "$DIGEST_FILE"
        echo "" >> "$DIGEST_FILE"
    done

    # Compress original files
    tar -czf "$ARCHIVE_DIR/instance-$instance-raw.tar.gz" \
        "$ARCHIVE_DIR"/*instance-$instance* --remove-files

    echo "✓ Digest created: $DIGEST_FILE"
    echo "✓ Raw archive: instance-$instance-raw.tar.gz"
done
```

---

## Implementation Steps

### 1. Manual Cleanup (One-Time)

```bash
cd /home/rakib232/github/atlasweb-mini

# Archive old STATUS messages (keep only 3 most recent per instance)
bash coordination/scripts/cleanup-message-queue.sh
```

### 2. Automated Cleanup (Cron Job)

```bash
# Add to crontab (run daily at 2 AM)
0 2 * * * cd /home/rakib232/github/atlasweb-mini && bash coordination/scripts/cleanup-message-queue.sh

# Monthly digest (run on 1st of each month)
0 3 1 * * cd /home/rakib232/github/atlasweb-mini && bash coordination/scripts/create-monthly-digest.sh
```

### 3. Instance Responsibility

**Each instance should:**
- Keep STATUS messages concise (4-5KB max)
- Archive completed task messages after 30 days
- Compress verbose logs before committing

---

## Expected Disk Savings

**Current State (without cleanup):**
- 13 files, ~144KB
- Growth rate: ~200KB/day (4 instances × 6 STATUS/day × 8KB)
- **30 days = 6MB+ without cleanup**

**With LIFO Cleanup:**
- Active messages: ~120KB (30KB × 4 instances)
- Archive (compressed): ~500KB/month
- **30 days = 1.5MB (75% reduction)**

**Annual Savings:**
- Without cleanup: ~72MB/year
- With cleanup: ~18MB/year
- **Savings: 54MB/year (75% reduction)**

---

## Message Lifecycle Example

**Day 1:**
```
instance-1/
├── STATUS-2025-10-26-0900.md (8KB)
├── WELCOME-INSTANCE-1.md (7KB)
├── TASK-LIST.md (11KB)
Total: 26KB
```

**Day 7 (6 days of STATUS messages):**
```
instance-1/
├── STATUS-2025-10-26-0900.md (8KB)
├── STATUS-2025-10-26-1300.md (8KB)
├── ...18 more STATUS files... (144KB)
├── WELCOME-INSTANCE-1.md (7KB)
├── TASK-LIST.md (11KB)
Total: 178KB ⚠️ Growing fast!
```

**Day 7 (after cleanup):**
```
instance-1/
├── STATUS-2025-11-01-2100.md (8KB)  ← Most recent
├── STATUS-2025-11-01-1700.md (8KB)  ← Recent
├── STATUS-2025-11-01-1300.md (8KB)  ← Recent
├── TASK-LIST.md (8KB)               ← Cleaned (completed removed)
Total: 32KB ✅ Lean!

archive/2025-10/
├── instance-1-october.tar.gz (45KB) ← Compressed archive
```

---

## Benefits

1. **Disk Efficiency:** 75% reduction in growth
2. **Git Performance:** Smaller repository, faster clone/pull
3. **Focus:** Only recent, relevant messages in active queue
4. **History Preserved:** All data archived, not deleted
5. **Searchable:** Compressed archives can be extracted when needed

---

## Recommendation

**Implement immediately:**
1. ✅ Create cleanup scripts
2. ✅ Run manual cleanup now (remove old STATUS messages)
3. ✅ Set up daily cron job
4. ✅ Document policy in CONSTITUTION.md

**Start with:**
- Keep 3 most recent STATUS per instance
- Archive BLOCKERs after resolution
- Monthly digest creation

This keeps the framework lean while preserving all history! 📉💾
