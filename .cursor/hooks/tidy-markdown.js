#!/usr/bin/env node
/*
 * afterFileEdit hook: tidy markdown files.
 * - strips trailing whitespace on each line
 * - collapses 3+ blank lines into one
 * - ensures the file ends with exactly one newline
 *
 * Only touches *.md files. Fails open: any error exits 0 so edits never break.
 */
"use strict";

const fs = require("fs");

function readStdin() {
  return new Promise((resolve) => {
    let data = "";
    process.stdin.setEncoding("utf8");
    process.stdin.on("data", (c) => (data += c));
    process.stdin.on("end", () => resolve(data));
    // If no stdin arrives, don't hang forever.
    setTimeout(() => resolve(data), 2000);
  });
}

(async () => {
  try {
    const raw = await readStdin();
    const input = raw ? JSON.parse(raw) : {};
    const ti = input.tool_input || {}; // Claude Code nests args here
    const filePath =
      input.file_path ||
      input.filePath ||
      input.path ||
      ti.file_path ||
      ti.path ||
      (input.file && input.file.path);

    if (!filePath || !/\.md$/i.test(filePath) || !fs.existsSync(filePath)) {
      process.stdout.write("{}");
      return;
    }

    const original = fs.readFileSync(filePath, "utf8");
    let tidy = original
      .split("\n")
      .map((line) => line.replace(/[ \t]+$/g, ""))
      .join("\n")
      .replace(/\n{3,}/g, "\n\n")
      .replace(/\s*$/g, "");
    tidy += "\n";

    if (tidy !== original) {
      fs.writeFileSync(filePath, tidy, "utf8");
    }
    process.stdout.write("{}");
  } catch (_e) {
    // Fail open.
    process.stdout.write("{}");
  }
  process.exit(0);
})();
