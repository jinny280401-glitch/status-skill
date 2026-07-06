---
name: status
description: 生成 AI 动态报告：Engram 最近记录时间线、各项目当前状态、当前 session 任务看板、可能漏记的事。触发词：/status、"状态报告"、"最近做了什么"、"项目状态"、"任务看板"、"AI 动态"
---

生成一份结构化的 AI 动态报告。按以下步骤收集数据，最后整合输出。

## 步骤 1：获取 Engram 最近记录

```bash
TOKEN=$(cat ~/.engram_token 2>/dev/null || echo "")
if [ -z "$TOKEN" ]; then
  echo '{"error":"NO_TOKEN_FILE"}'
else
  curl -s --connect-timeout 3 \
    -H "X-API-Token: ${TOKEN}" \
    http://127.0.0.1:8766/export
fi
```

从返回 JSON 的 `recent_lessons` 数组提取每条的 `timestamp`（取前10位）、`summary`、`domain`、`detail`（截取前80字）。按 timestamp 降序取最近 10 条。

如果请求失败或超时，标记 Engram 为离线，跳过此板块和漏记检测板块。

## 步骤 2：读取项目状态

读取文件：`/Users/Zhuanz/.claude/projects/-Users-Zhuanz/memory/MEMORY.md`

筛选所有 `project_` 开头文件名的条目（格式：`- [标题](文件名) — 描述`），提取标题和描述。

重点关注这些活跃项目（描述里含"待"、"中"、"阻塞"、"等待"、"进行"、"部署"、"审批"的）：
- `project_finance_suite*`、`project_wind_alice*`、`project_finance_suite_security*`
- `project_openclaw*`、`project_linmeimei*`
- `project_trading_system*`
- `project_hermes*`、`project_xiayizhou*`
- `project_huafu*`、`project_minshang*`
- `exam_*`（特殊：检查日期是否已过）

## 步骤 3：读取当前 session 任务看板

```bash
python3 - <<'PYEOF'
import os, json, glob
from pathlib import Path

def read_int(path):
    try:
        return int(open(path).read().strip() or "0")
    except Exception:
        return 0

def current_session_from_transcript():
    for key in ("CLAUDE_TRANSCRIPT_PATH", "TRANSCRIPT_PATH"):
        p = os.environ.get(key)
        if p and p.endswith(".jsonl"):
            return Path(p).stem, p
    return None, None

tasks_root = os.path.expanduser("~/.claude/tasks")
if not os.path.exists(tasks_root):
    print("NO_TASKS_DIR")
else:
    session_id = os.environ.get("CLAUDE_SESSION_ID") or os.environ.get("CLAUDE_CODE_SESSION_ID")
    source = "env"
    transcript_path = None
    if not session_id:
        session_id, transcript_path = current_session_from_transcript()
        source = "transcript_env" if session_id else "unknown"

    if not session_id:
        print("TASK_SOURCE_UNKNOWN:NO_CURRENT_SESSION_ID")
    else:
        task_dir = os.path.join(tasks_root, session_id)
        task_files = sorted(glob.glob(os.path.join(task_dir, "*.json")))
        highwatermark = read_int(os.path.join(task_dir, ".highwatermark"))
        print(f"SESSION:{session_id}:SOURCE:{source}")
        if transcript_path:
            print(f"TRANSCRIPT:{transcript_path}")
        if not os.path.isdir(task_dir):
            print(f"TASK_STORE_MISMATCH:NO_TASK_DIR:HIGHWATERMARK:{highwatermark}")
        elif highwatermark > 0 and not task_files:
            print(f"TASK_STORE_MISMATCH:HIGHWATERMARK:{highwatermark}:JSON_FILES:0")
        elif not task_files:
            print("TASK_SOURCE_UNKNOWN:NO_TASK_FILES")
        else:
            for f in task_files:
                try:
                    t = json.load(open(f))
                    status = t.get("status", "?")
                    subject = t.get("subject", "?")
                    icon = "✅" if status == "completed" else ("⏳" if status == "in_progress" else "○")
                    print(f"  {icon} {subject}")
                except Exception:
                    pass
            total = len(task_files)
            done = sum(1 for f in task_files if json.load(open(f)).get("status") == "completed")
            print(f"PROGRESS:{done}/{total}")

        # Do not fall back to a previous session as if it were current.
        # Show only a diagnostic pointer to prevent mixing historical task boards.
        previous = []
        for d in os.listdir(tasks_root):
            p = os.path.join(tasks_root, d)
            if not os.path.isdir(p) or d == session_id:
                continue
            count = len(glob.glob(os.path.join(p, "*.json")))
            if count:
                previous.append((os.path.getmtime(p), d, count))
        if previous and not task_files:
            _, prev_id, prev_count = max(previous)
            print(f"PREVIOUS_SESSION_WITH_TASKS:{prev_id}:COUNT:{prev_count}:NOT_CURRENT")
PYEOF
```

如果输出 `TASK_SOURCE_UNKNOWN` 或 `TASK_STORE_MISMATCH`：
- 不要写成"当前 session 无任务"。
- 不要回退展示旧 session 任务作为当前任务。
- 显示为"任务来源未知 / 任务存储不一致"，并附上 previous session 只能作为诊断指针。

## 步骤 4：漏记检测

仅在 Engram 在线时执行。

从步骤 1 的 lessons 中提取最近 7 天内出现过的 domain 列表（小写）。

对以下活跃项目，检查对应 domain 是否在最近 7 天有记录：

| 项目 | 对应 domain |
|---|---|
| finance-suite / wind-alice | finance-suite |
| openclaw / linmeimei | openclaw |
| trading-system | trading-system |
| hermes / xiayizhou | hermes |

如果某个进行中项目的 domain 最近 7 天无记录，标记为 `⚠️ 可能漏记`。

`exam_*` 条目：检查描述里的日期，如果考试日期已过，标记为 `ℹ️ 建议归档`。

## 步骤 5：整合输出

用以下格式输出报告（纯文本，不要 markdown 代码块包裹）：

```
╔══════════════════════════════════════════════════════════╗
║         AI 动态报告  <当前日期时间>                       ║
╚══════════════════════════════════════════════════════════╝

━━━ 📅 最近记录（Engram 时间线）━━━━━━━━━━━━━━━━━━━━━━━━━━━━

<日期>  [<domain>]  <summary>
<日期>  [<domain>]  <summary>
...（最近 10 条，如 Engram 离线则显示"⚠️ Engram 离线，时间线不可用"）

━━━ 🗂️  项目状态（来自 MEMORY.md，非实时）━━━━━━━━━━━━━━━━━━

<项目名>    <描述摘要，截取前60字>
...（只显示活跃项目，其余折叠为"另有 N 个已完成/归档项目"）

━━━ ✅ 当前 Session 任务看板 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Session: <session-id 前8位>...

  ✅ <已完成任务>
  ⏳ <进行中任务>
  ○  <待开始任务>

进度：<done>/<total> 完成

━━━ 🔍 可能漏记的事 ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

  ⚠️  <domain> — 最近 7 天 Engram 无记录，MEMORY 显示进行中
  ℹ️  exam — 考试日期已过，建议归档
  （如 Engram 离线则显示"⚠️ Engram 离线，漏记检测不可用"）
  （如无漏记则显示"✓ 近期记录完整"）

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
Engram: <在线 ✓ / 离线 ✗>  |  记忆文件: <N> 条  |  <时间>
```
