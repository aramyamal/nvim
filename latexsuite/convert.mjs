// Convert Obsidian Latex Suite snippets to JSON for LuaSnip (loaded by snippets/tex.lua).
// Usage: node ~/.config/nvim/latexsuite/convert.mjs  (rerun after editing latexsnippets.js)
import fs from "node:fs";
import os from "node:os";
import path from "node:path";

const VAULT = path.join(os.homedir(), "repos/everything");
const SRC = path.join(VAULT, "latexsnippets.js");
const DATA = path.join(VAULT, ".obsidian/plugins/obsidian-latex-suite/data.json");
const OUT = path.join(os.homedir(), ".config/nvim/latexsuite/snippets.json");

// Markdown-only snippets that make no sense in .tex files, and LaTeX replacements
// (\norm is a macro in the assignment templates; MathJax in Obsidian has no \norm).
const SKIP = new Set(["mdef", "mthm", "mex", "mcor", "mlem", "mprop", "mproo", "mrem", "**iff", "--", "–-", "—-",
  "(", "[", "{"]); // brackets: nvim-autopairs already closes them
const OVERRIDE = { dm: "\\[\n$0\n\\]", norm: "\\norm{$0}$1" };

const snippets = new Function("return " + fs.readFileSync(SRC, "utf8"))();
const vars = JSON.parse(JSON.parse(fs.readFileSync(DATA, "utf8")).snippetVariables);
const subVars = (s) => s.replace(/\$\{[A-Z_]+\}/g, (m) => (m in vars ? vars[m] : m));

// JS regex source -> vim very-magic regex (LuaSnip appends "$").
function toVim(src) {
  const lit = (c) => {
    if (/[A-Za-z0-9_ ]/.test(c)) return c;
    if ("(){}|+?=@<>%&~.*^$[]\\".includes(c)) return "\\" + c;
    return c;
  };
  let out = "\\v\\C", inClass = false;
  for (let i = 0; i < src.length; i++) {
    const c = src[i];
    if (c === "\\") {
      const n = src[++i];
      if (inClass) {
        if (n === "s") out += " \\t";
        else if (n === "d") out += "0-9";
        else if ("\\]^-n".includes(n)) out += "\\" + n;
        else out += n;
      } else if ("dDwWsS".includes(n)) out += "\\" + n;
      else if (n === "b") out += "%(<|>)";
      else out += lit(n);
      continue;
    }
    if (inClass) { if (c === "]") inClass = false; out += c; continue; }
    if (c === "[") { inClass = true; out += c; if (src[i + 1] === "^") { out += "^"; i++; } continue; }
    out += "()|+*?.^$".includes(c) ? c : lit(c);
  }
  return out;
}

// Latex Suite replacement -> LSP snippet body. Latex Suite's $0 is the first tabstop,
// so every tabstop shifts by one; [[n]] are regex captures.
function toBody(rep) {
  const esc = (s) => s.replace(/[\\$}]/g, (m) => "\\" + m);
  let out = "";
  for (let i = 0; i < rep.length; ) {
    let m;
    const rest = rep.slice(i);
    if ((m = rest.match(/^\$(\d)/))) { out += "${" + (+m[1] + 1) + "}"; i += m[0].length; }
    else if ((m = rest.match(/^\$\{(\d):([^}]*)\}/))) { out += "${" + (+m[1] + 1) + ":" + esc(m[2]) + "}"; i += m[0].length; }
    else if ((m = rest.match(/^\[\[(\d)\]\]/))) { out += "${LS_CAPTURE_" + (+m[1] + 1) + "}"; i += m[0].length; }
    else { out += esc(rep[i]); i++; }
  }
  return out;
}

const out = [], skipped = [];
for (const sn of snippets) {
  const isRegex = sn.trigger instanceof RegExp || (sn.options || "").includes("r");
  const trigSrc = sn.trigger instanceof RegExp ? sn.trigger.source : sn.trigger;
  const opts = sn.options || "";
  if (typeof sn.replacement !== "string") { skipped.push(trigSrc + " (function, see tex.lua)"); continue; }
  if (SKIP.has(trigSrc)) { skipped.push(trigSrc + " (markdown only)"); continue; }
  if (sn.replacement.includes("${VISUAL}")) { skipped.push(trigSrc + " (visual)"); continue; }
  const mode = opts.includes("m") ? "math" : opts.includes("M") ? "display" : opts.includes("n") ? "inline" : opts.includes("t") ? "text" : "any";
  out.push({
    trig: isRegex ? toVim(subVars(trigSrc)) : trigSrc,
    regex: isRegex,
    body: toBody(OVERRIDE[trigSrc] ?? sn.replacement),
    mode,
    auto: opts.includes("A"),
    word: opts.includes("w"),
    priority: 1000 + 10 * (sn.priority || 0),
    desc: sn.description || trigSrc,
  });
}
fs.writeFileSync(OUT, JSON.stringify(out, null, 1));
console.log(`wrote ${out.length} snippets to ${OUT}; skipped ${skipped.length}:`);
for (const s of skipped) console.log("  " + s);
