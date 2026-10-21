#!/usr/bin/env bun

import { LinearClient } from "@linear/sdk";
import { readFile, writeFile } from "fs/promises";

const TODO_FILE = `${process.env.HOME}/Development/equimatch/todo.md`;

const STATUS_ORDER = ["In Progress", "Todo", "Review", "Backlog", "Icebox"];

const PRIORITY_LABELS: Record<number, string> = {
  0: "No priority",
  1: "Urgent",
  2: "High",
  3: "Medium",
  4: "Low",
};

interface Issue {
  identifier: string;
  title: string;
  status: string;
  priority: string;
}

interface Row {
  type: "header" | "issue";
  label: string;
  issue?: Issue;
  selected?: boolean;
}

function groupByStatus(issues: Issue[]): Map<string, Issue[]> {
  const groups = new Map<string, Issue[]>();
  for (const issue of issues) {
    const group = groups.get(issue.status) || [];
    group.push(issue);
    groups.set(issue.status, group);
  }
  return groups;
}

function buildRows(groups: Map<string, Issue[]>): Row[] {
  const rows: Row[] = [];
  const sortedStatuses = [...groups.keys()].sort((a, b) => {
    const ai = STATUS_ORDER.indexOf(a);
    const bi = STATUS_ORDER.indexOf(b);
    return (ai === -1 ? STATUS_ORDER.length : ai) - (bi === -1 ? STATUS_ORDER.length : bi);
  });
  for (const status of sortedStatuses) {
    const issues = groups.get(status)!;
    rows.push({ type: "header", label: status });
    for (const issue of issues) {
      rows.push({ type: "issue", label: `[${issue.identifier}] [${issue.priority}] ${issue.title}`, issue, selected: false });
    }
  }
  return rows;
}

function render(rows: Row[], cursor: number) {
  const lines: string[] = [
    "\x1b[1mSelect todos for today\x1b[0m  (↑/↓ move, x toggle, enter confirm)\n",
  ];

  for (let i = 0; i < rows.length; i++) {
    const row = rows[i];
    if (row.type === "header") {
      lines.push(`\n  \x1b[1;33m${row.label}\x1b[0m`);
    } else {
      const pointer = i === cursor ? "\x1b[36m❯\x1b[0m" : " ";
      const check = row.selected ? "\x1b[32m✔\x1b[0m" : " ";
      const text = i === cursor ? `\x1b[36m${row.label}\x1b[0m` : row.label;
      lines.push(`  ${pointer} ${check} ${text}`);
    }
  }

  lines.push("");
  return lines.join("\n");
}

async function interactiveSelect(rows: Row[]): Promise<Issue[]> {
  let cursor = rows.findIndex((r) => r.type === "issue");
  if (cursor === -1) return [];

  const { stdin, stdout } = process;
  stdin.setRawMode(true);
  stdin.resume();

  function draw() {
    stdout.write("\x1b[2J\x1b[H");
    stdout.write(render(rows, cursor));
  }

  function moveCursor(direction: number) {
    let next = cursor + direction;
    while (next >= 0 && next < rows.length && rows[next].type === "header") {
      next += direction;
    }
    if (next >= 0 && next < rows.length) {
      cursor = next;
    }
  }

  draw();

  for await (const chunk of stdin) {
    const key = Buffer.isBuffer(chunk) ? chunk.toString("utf8") : String(chunk);

    if (key === "\x1b[A") {
      moveCursor(-1);
      draw();
    } else if (key === "\x1b[B") {
      moveCursor(1);
      draw();
    } else if (key === "x") {
      const row = rows[cursor];
      if (row.type === "issue") {
        row.selected = !row.selected;
      }
      draw();
    } else if (key === "\r" || key === "\n") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      return rows
        .filter((r) => r.type === "issue" && r.selected)
        .map((r) => r.issue!);
    } else if (key === "\x03" || key === "q") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      process.exit(0);
    }
  }

  return [];
}

async function getMyTodos() {
  const apiKey = process.env.LINEAR_API_KEY;

  if (!apiKey) {
    console.error("Error: LINEAR_API_KEY environment variable is not set");
    process.exit(1);
  }

  const client = new LinearClient({ apiKey });

  try {
    const me = await client.viewer;
    const assignedIssues = await me.assignedIssues({
      filter: {
        state: {
          type: { nin: ["completed", "canceled"] },
        },
      },
    });

    if (assignedIssues.nodes.length === 0) {
      console.log("No open todos assigned to you.");
      return;
    }

    const issues: Issue[] = await Promise.all(
      assignedIssues.nodes.map(async (issue) => {
        const state = await issue.state;
        return {
          identifier: issue.identifier,
          title: issue.title,
          status: state?.name || "Unknown",
          priority: PRIORITY_LABELS[issue.priority] || "No priority",
        };
      })
    );

    const groups = groupByStatus(issues);
    const rows = buildRows(groups);
    const selected = await interactiveSelect(rows);

    if (selected.length === 0) {
      console.log("No todos selected. Exiting.");
      return;
    }

    const now = new Date();
    const dateHeader = `${now.getDate()}.${now.getMonth() + 1}.${String(now.getFullYear()).slice(2)}`;
    const newSection = [
      `## ${dateHeader}`,
      "",
      ...selected.map((issue) => `- [] ${issue.title}`),
      "",
    ].join("\n");

    const existing = await readFile(TODO_FILE, "utf8");
    const headingEnd = existing.indexOf("\n");
    const before = existing.slice(0, headingEnd + 1);
    const after = existing.slice(headingEnd + 1);
    await writeFile(TODO_FILE, `${before}${newSection}\n${after}`);

    console.log(`Added ${selected.length} todo(s) to ${TODO_FILE}:`);
    selected.forEach((issue) => console.log(`  - ${issue.title}`));
  } catch (error) {
    console.error(`Error fetching todos: ${error}`);
    process.exit(1);
  }
}

getMyTodos();
