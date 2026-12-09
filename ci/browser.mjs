#!/usr/bin/env node
// The Atlas's own browser checks, on your own machine (no workflow installs a browser).
// It starts a fresh copy of the app and checks, in Playwright Chromium:
//   - the timeline's keyboard picker (#ladderPick): Tab reaches it; a choice opens the
//     card a tap opens and focus stays on the picker; the card's text goes to a polite
//     live region (#ladderPickLive) that sits in no other; the card is the next stop in
//     the tab order; Escape (on the card or on the picker) closes it and returns the
//     picker to its prompt; a tapped card closed with Escape or its close button leaves
//     focus on the picker; a site switch clears the card, the choice and the live region,
//     a tab switch keeps the card and the choice;
//   - the One link year picker (#scatterYearPick): a choice keeps focus on the picker and
//     shows the year's detail; it holds one card (a new year closes the one before, the
//     prompt closes it); Escape on the picker clears the year, its detail and its card;
//   - the exports: feed_note in the year-pairs CSV and in the unusual-year QC rows,
//     feed_notes as the last column of the annual CSV and of the report's annual signals,
//     read back field by field.
// A native select's arrow keys cannot be driven in a headless browser on macOS (the menu
// is native), so a choice is made by type-ahead (a digit) or by selectOption().
//
//   node ci/browser.mjs       BROWSER_PORT sets the app's port (default BOOT_PORT + 2)
//
// Exit 0 with one line and nothing checked when Playwright cannot be imported (NODE_PATH
// as for ci/phone.mjs) or Chromium does not start. The app runs with NEON_TOKEN removed
// and outside HTTP sent to a closed local port; the browser refuses neonscience.org.

import { spawn } from "node:child_process";
import { closeSync, mkdtempSync, openSync, readFileSync } from "node:fs";
import { createRequire } from "node:module";
import net from "node:net";
import { tmpdir } from "node:os";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

const root = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const skip = (why) => { console.log(`browser check skipped: ${why}`); process.exit(0); };
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
let chromium;
try { ({ chromium } = createRequire(import.meta.url)("playwright")); }
catch { skip("Playwright cannot be imported (npm install -g playwright; set NODE_PATH to `npm root -g`)"); }
const port = Number(process.env.BROWSER_PORT || Number(process.env.BOOT_PORT || 7461) + 2);
const base = `http://127.0.0.1:${port}`;
let browser;
try { browser = await chromium.launch(); }
catch (e) { skip(`Chromium did not start (npx playwright install chromium): ${String(e.message).split("\n")[0]}`); }
const listening = (p) => new Promise((done) => {
  const s = net.connect({ port: p, host: "127.0.0.1" });
  s.once("connect", () => { s.destroy(); done(true); });
  s.once("error", () => done(false));
});
if (await listening(port)) { await browser.close(); console.error(`port ${port} is in use; set BROWSER_PORT`); process.exit(1); }

const env = { ...process.env };
delete env.NEON_TOKEN;
for (const k of ["http_proxy", "https_proxy", "HTTP_PROXY", "HTTPS_PROXY", "ALL_PROXY"]) env[k] = "http://127.0.0.1:9";
env.no_proxy = env.NO_PROXY = "127.0.0.1,localhost";
const dir = mkdtempSync(join(tmpdir(), "atlas-browser-"));
const logPath = join(dir, "app.log");
const logFd = openSync(logPath, "w");
const app = spawn(process.env.RSCRIPT || "Rscript",
  ["--vanilla", "-e", `shiny::runApp('.', port = ${port}, host = '127.0.0.1', launch.browser = FALSE)`],
  { cwd: root, env, stdio: ["ignore", logFd, logFd], detached: true });

const results = [];
const errors = [];
const check = (name, ok, detail) => results.push({ name, ok: !!ok, detail });

// ---- helpers run in the page ----
const pinOf = () => {
  const pin = Array.from(document.querySelectorAll(".cascade-pin")).find((x) => x.closest(".cascade-pinnable")?.querySelector("#ladderPlot"));
  if (!pin) return null;
  const c = pin.cloneNode(true); c.querySelector(".cascade-pin-close")?.remove();
  return { key: pin.__key, text: c.textContent.replace(/\s+/g, " ").trim(), title: pin.querySelector(".pin-title")?.textContent || "",
           dds: Array.from(pin.querySelectorAll(".pin-dl dd")).map((d) => d.textContent) };
};
const where = () => { const a = document.activeElement; return !a ? "nothing" : a === document.body ? "BODY" : `${a.tagName}${a.id ? "#" + a.id : ""}${a.classList.contains("cascade-pin") ? ".cascade-pin" : ""}${a.classList.contains("cascade-pin-close") ? ".cascade-pin-close" : ""}`; };
const pointXY = (key) => {
  const gd = document.getElementById("ladderPlot");
  for (const t of gd._fullData) {
    const cd = (t._input && t._input.customdata) || t.customdata; const arr = Array.isArray(cd) ? cd : [cd];
    const i = arr.indexOf(key);
    if (i >= 0) {
      const fl = gd._fullLayout, xa = fl[t.xaxis.replace(/^x/, "xaxis")], ya = fl[t.yaxis.replace(/^y/, "yaxis")];
      const xs = (t._input && t._input.x) || t.x, ys = (t._input && t._input.y) || t.y, g = gd.getBoundingClientRect();
      return { x: g.left + xa._offset + xa.l2p(xs[i]), y: g.top + ya._offset + ya.l2p(ys[i]) };
    }
  }
  return null;
};
function csv(text) {   // rows of fields, quotes honoured, comment lines (#) skipped
  const body = text.split(/\n/).filter((l) => !l.startsWith("#")).join("\n");
  const rows = []; let row = [], f = "", q = false;
  for (let i = 0; i < body.length; i++) {
    const c = body[i];
    if (q) { if (c === '"' && body[i + 1] === '"') { f += '"'; i++; } else if (c === '"') q = false; else f += c; continue; }
    if (c === '"') q = true; else if (c === ",") { row.push(f); f = ""; }
    else if (c === "\n") { row.push(f); if (row.length > 1 || row[0] !== "") rows.push(row); row = []; f = ""; } else if (c !== "\r") f += c;
  }
  if (f !== "" || row.length) { row.push(f); rows.push(row); }
  return rows;
}

try {
  for (let t0 = Date.now(); !(await listening(port)); await sleep(250)) {
    if (app.exitCode !== null) throw new Error(`the app stopped while it was starting (log: ${logPath})`);
    if (Date.now() - t0 > 180000) throw new Error(`the app did not listen on port ${port} within 3 minutes (log: ${logPath})`);
  }
  const session = async (opts) => {
    const ctx = await browser.newContext({ ...opts, acceptDownloads: true });
    await ctx.route(/neonscience\.org/i, (r) => r.abort());
    const p = await ctx.newPage();
    p.on("pageerror", (e) => errors.push(String(e.message)));
    p.on("console", (m) => { if (m.type() === "error") errors.push(m.text()); });
    p.idle = async (ms = 700) => { await p.waitForFunction(() => window.Shiny && !document.documentElement.classList.contains("shiny-busy"), null, { timeout: 90000 }).catch(() => {}); await p.waitForTimeout(ms); };
    p.open = async (site) => {
      await p.goto(`${base}/?site=${site}`, { waitUntil: "domcontentloaded", timeout: 120000 });
      await p.waitForFunction((s) => (document.querySelector("#heroStats")?.textContent || "").includes(s), site, { timeout: 120000 });
      await p.waitForFunction(() => document.getElementById("ladderPlot")?._fullData?.length > 0, null, { timeout: 90000 });
      await p.idle(1000);
    };
    p.ctx = ctx;
    return p;
  };
  // Each part runs on its own page: one that stops (an element that never comes) is
  // reported and the next part still runs.
  const section = async (name, opts, body) => {
    const p = await session(opts);
    try { await body(p); }
    catch (e) { check(`${name}: the run`, false, String(e.message).split("\n")[0]); }
    finally { await p.ctx.close().catch(() => {}); }
  };

  // ---- the timeline picker, keyboard only, 1440 px ----
  await section("the timeline picker by keyboard at 1440 px", { viewport: { width: 1440, height: 900 } }, async (p) => {
    await p.open("SRER");
    await p.evaluate(() => document.activeElement && document.activeElement.blur());
    let n = 0;
    for (; n < 160 && (await p.evaluate(() => document.activeElement?.id)) !== "ladderPick"; n++) await p.keyboard.press("Tab");
    check("Tab reaches the timeline picker", n < 160, `${n} presses`);
    if (n < 160) {
      await p.keyboard.press("2"); await p.waitForTimeout(500);
      const pin = await p.evaluate(pinOf), value = await p.evaluate(() => document.getElementById("ladderPick").value);
      const live = await p.evaluate(() => document.getElementById("ladderPickLive")?.textContent || "");
      check("a choice by type-ahead opens that card and keeps focus on the picker",
        pin && pin.key === value && (await p.evaluate(where)) === "SELECT#ladderPick", `${value}, focus ${await p.evaluate(where)}`);
      check("the card's text goes to the picker's polite live region",
        pin && live.startsWith(pin.title) && pin.dds.every((d) => live.includes(d.replace(/\s+/g, " ").trim())) &&
        (await p.evaluate(() => { const l = document.getElementById("ladderPickLive"); return l && l.getAttribute("aria-live") === "polite" && l.getAttribute("role") === "status" && !l.parentElement.closest("[aria-live]"); })),
        live.slice(0, 80));
      await p.keyboard.press("Tab"); const t1 = await p.evaluate(where);
      await p.keyboard.press("Tab"); const t2 = await p.evaluate(where);
      check("the card is the next stop after the picker, then its close button", t1 === "DIV.cascade-pin" && t2 === "BUTTON.cascade-pin-close", `${t1}, ${t2}`);
      await p.keyboard.press("Escape"); await p.waitForTimeout(300);
      check("Escape in the card closes it, focus on the picker at its prompt",
        !(await p.evaluate(pinOf)) && (await p.evaluate(where)) === "SELECT#ladderPick" && (await p.evaluate(() => document.getElementById("ladderPick").value)) === "",
        await p.evaluate(where));
      await p.keyboard.press("2"); await p.waitForTimeout(500);
      await p.keyboard.press("Escape"); await p.waitForTimeout(300);
      check("Escape on the picker closes its card and returns it to its prompt",
        !(await p.evaluate(pinOf)) && (await p.evaluate(() => document.getElementById("ladderPick").value)) === "" &&
        (await p.evaluate(() => document.getElementById("ladderPickLive").textContent)) === "" && (await p.evaluate(where)) === "SELECT#ladderPick",
        await p.evaluate(where));
      await p.selectOption("#ladderPick", "beetle_activity|2023"); await p.waitForTimeout(500);
      const b = await p.evaluate(pinOf);
      check("SRER ground beetles 2023 from the picker carries its feed note", b && b.text.includes("Note from the Ground Beetles app: 6 plots per site from 2023"), b && b.key);
      await p.evaluate(() => document.querySelector('a[data-bs-toggle="tab"][data-value="link"]').click()); await p.idle();
      await p.evaluate(() => document.querySelector('a[data-bs-toggle="tab"][data-value="site"]').click()); await p.idle();
      const kept = await p.evaluate(pinOf);
      check("a tab switch keeps the card and the choice together",
        kept && kept.key === "beetle_activity|2023" && (await p.evaluate(() => document.getElementById("ladderPick").value)) === "beetle_activity|2023", kept && kept.key);
      await p.evaluate(() => { const s = document.getElementById("site"); if (s.selectize) s.selectize.setValue("JORN"); });
      await p.waitForFunction(() => (document.querySelector("#heroStats")?.textContent || "").includes("JORN"), null, { timeout: 90000 }); await p.idle(1200);
      check("a site switch clears the card, the choice and the live region",
        !(await p.evaluate(pinOf)) && (await p.evaluate(() => document.getElementById("ladderPick")?.value)) === "" &&
        (await p.evaluate(() => document.getElementById("ladderPickLive")?.textContent)) === "", "JORN");
    }
  });

  // ---- tapped cards and the same card from the picker, 375 px ----
  await section("tapped cards and the picker at 375 px", { viewport: { width: 375, height: 812 }, hasTouch: true, isMobile: true, deviceScaleFactor: 2 }, async (p) => {
    for (const [site, key] of [["SRER", "beetle_activity|2023"], ["ABBY", "beetle_activity|2016"], ["JORN", "mammal_cpue|2016"]]) {
      await p.open(site);
      await p.evaluate(() => document.getElementById("ladderPlot").scrollIntoView({ block: "center", behavior: "instant" })); await p.waitForTimeout(700);
      const xy = await p.evaluate(pointXY, key);
      if (!xy) { check(`${site} ${key} is drawn`, false, "no point"); continue; }
      await p.touchscreen.tap(xy.x, xy.y); await p.waitForTimeout(600);
      const tap = await p.evaluate(pinOf);
      await p.keyboard.press("Escape"); await p.waitForTimeout(300);
      const f1 = await p.evaluate(where);
      await p.touchscreen.tap(xy.x, xy.y); await p.waitForTimeout(600);
      const c = await p.evaluate(() => { const b = document.querySelector(".cascade-pin .cascade-pin-close")?.getBoundingClientRect(); return b ? { x: b.left + b.width / 2, y: b.top + b.height / 2 } : null; });
      if (c) { await p.touchscreen.tap(c.x, c.y); await p.waitForTimeout(400); }
      const f2 = await p.evaluate(where);
      await p.selectOption("#ladderPick", key); await p.waitForTimeout(500);
      const sel = await p.evaluate(pinOf), f3 = await p.evaluate(where);
      check(`${site} ${key}: a tapped card closed with Escape or its close button leaves focus on the picker`, f1 === "SELECT#ladderPick" && f2 === "SELECT#ladderPick", `${f1}, ${f2}`);
      check(`${site} ${key}: the picker opens the card a tap opens, focus stays on the picker`,
        tap && sel && tap.key === key && sel.text === tap.text && f3 === "SELECT#ladderPick", `${tap && tap.key}, ${f3}`);
      await p.keyboard.press("Escape"); await p.waitForTimeout(300);
    }
    check("no sideways scroll at 375 px", (await p.evaluate(() => document.documentElement.scrollWidth - window.innerWidth)) <= 0, "");
  });

  // ---- the One link year picker and the exports, 1440 px ----
  await section("the One link picker and the exports at 1440 px", { viewport: { width: 1440, height: 900 } }, async (p) => {
    const grab = async (sel) => {
      await p.waitForSelector(sel, { state: "attached", timeout: 30000 });
      const [d] = await Promise.all([p.waitForEvent("download", { timeout: 60000 }), p.evaluate((s) => document.querySelector(s).click(), sel)]);
      const path = join(dir, d.suggestedFilename()); await d.saveAs(path); return readFileSync(path, "utf8");
    };
    const table = (text, what) => {
      const rows = csv(text); const widths = [...new Set(rows.map((r) => r.length))];
      if (widths.length !== 1) check(`${what} keeps one field count on every line`, false, widths.join("/"));
      return { head: rows[0], rows: rows.slice(1) };
    };
    for (const site of ["SRER", "ABBY"]) {
      await p.open(site);
      await p.evaluate(() => document.querySelector('a[data-bs-toggle="tab"][data-value="link"]').click()); await p.idle();
      const opts = await p.evaluate(() => Array.from(document.querySelectorAll("#linkPick option")).map((o) => o.value));
      for (const v of ["beetle_activity", ...opts]) { await p.selectOption("#linkPick", v).catch(() => {}); await p.idle(900); if (await p.evaluate(() => !!document.querySelector("#dlPairs"))) break; }
      if (site === "SRER") {
        await p.selectOption("#linkPick", "beetle_activity").catch(() => {}); await p.idle(900);
        await p.waitForSelector("#scatterYearPick", { timeout: 30000 });
        const scatterPins = () => p.evaluate(() => { const g = document.getElementById("linkScatter"); return g ? Array.from(g.parentNode.querySelectorAll(".cascade-pin")).map((x) => x.__key) : []; });
        await p.focus("#scatterYearPick");
        await p.keyboard.press("2"); await p.idle(900);
        const v = await p.evaluate(() => document.getElementById("scatterYearPick").value);
        const detail = await p.evaluate(() => (document.getElementById("scatterDetail")?.textContent || "").trim().length);
        check("a One link year choice keeps focus on its picker; the detail shows in its output's polite live region",
          v !== "" && detail > 0 && (await p.evaluate(where)) === "SELECT#scatterYearPick" &&
          (await p.evaluate(() => document.getElementById("scatterDetail")?.getAttribute("aria-live"))) === "polite", `${v}, focus ${await p.evaluate(where)}`);
        const other = (await p.evaluate(() => Array.from(document.querySelectorAll("#scatterYearPick option")).map((o) => o.value))).find((y) => y && y !== v);
        await p.selectOption("#scatterYearPick", other); await p.idle(900);
        const k1 = await scatterPins();
        await p.selectOption("#scatterYearPick", ""); await p.idle(900);
        const k2 = await scatterPins();
        check("the One link picker holds one card: a new year closes the one before, the prompt closes it",
          k1.length === 1 && k1[0] === other && k2.length === 0, `${k1.join(",")}, then ${k2.length}`);
        await p.focus("#scatterYearPick"); await p.keyboard.press("2"); await p.idle(900);
        await p.keyboard.press("Escape"); await p.idle(900);
        check("Escape on the One link picker clears the year, its detail and its card",
          (await p.evaluate(() => document.getElementById("scatterYearPick").value)) === "" &&
          (await p.evaluate(() => (document.getElementById("scatterDetail")?.textContent || "").trim().length)) === 0 &&
          (await p.evaluate(() => { const g = document.getElementById("linkScatter"); return g ? g.parentNode.querySelectorAll(".cascade-pin").length : 0; })) === 0 &&
          (await p.evaluate(where)) === "SELECT#scatterYearPick", await p.evaluate(where));
      }
      const pairs = table(await grab("#dlPairs"), `${site} year-pairs CSV`);
      const ni = pairs.head.indexOf("feed_note"), ri = pairs.head.indexOf("response"), yi = pairs.head.indexOf("response_year");
      if (site === "SRER") {
        const b = pairs.rows.filter((r) => r[ri] === "beetle_activity" && r[yi] === "2023").map((r) => r[ni]);
        check("SRER year-pairs CSV: ground beetles 2023 reads \"6 plots per site from 2023\" in feed_note", ni >= 0 && b.length && b.every((x) => x === "6 plots per site from 2023"), b.join(" / "));
      } else check(`${site} year-pairs CSV: feed_note is there and empty on every row`, ni >= 0 && pairs.rows.every((r) => r[ni] === ""), `${pairs.rows.length} rows`);
      const rep = await grab("#dlReport");
      const lines = rep.split("\n"), at = lines.indexOf("## Annual signals (one row per year)");
      const sect = at < 0 ? null : table(lines.slice(at + 1, at + 1 + lines.slice(at + 1).indexOf("")).join("\n"), `${site} report annual signals`);
      const r23 = sect && sect.rows.find((r) => r[sect.head.indexOf("year")] === "2023");
      check(`${site} report CSV: feed_notes is the last column of the annual signals`, sect && sect.head[sect.head.length - 1] === "feed_notes" &&
        rep.includes("\n# feed_notes (the last column of the annual signals) = ") &&
        (site !== "SRER" || (r23 && r23[r23.length - 1].split(" | ").includes("beetle_activity: 6 plots per site from 2023"))),
        sect ? sect.head[sect.head.length - 1] : "no section");
      await p.evaluate(() => document.querySelector('a[data-bs-toggle="tab"][data-value="about"]').click()); await p.idle(900);
      const ann = table(await grab("#dlAnnual"), `${site} annual CSV`);
      const fi = ann.head.indexOf("feed_notes");
      const y23 = ann.rows.find((r) => r[0] === "2023");
      check(`${site} annual CSV: feed_notes is the last column, <column>: <note> joined with " | "`, fi === ann.head.length - 1 &&
        ann.rows.every((r) => r[fi] === "" || r[fi].split(" | ").every((x) => ann.head.includes(x.split(": ")[0]))) &&
        (site !== "SRER" || (y23 && y23[fi].split(" | ").includes("beetle_activity: 6 plots per site from 2023"))), fi >= 0 ? `${ann.rows.filter((r) => r[fi]).length} of ${ann.rows.length} years noted` : "no column");
      if (site === "ABBY") {
        await p.evaluate(() => document.querySelector('[data-shiny-input="qcInspect"][data-shiny-value="unusual_year"]')?.click()); await p.idle(900);
        const qtext = await grab("#dlQcFlag"), q = table(qtext, "ABBY unusual-year QC CSV"), qi = q.head.indexOf("feed_note");
        check("ABBY unusual-year QC CSV: feed_note, one row noted and one empty", qi >= 0 && qtext.includes("\n# feed_note = the note the product app wrote") &&
          q.rows.filter((r) => r[qi]).length === 1 && q.rows.filter((r) => !r[qi]).length === 1, qi >= 0 ? `${q.rows.length} rows` : "no column");
      }
    }
  });
} catch (e) {
  check("the run", false, String(e.message).split("\n")[0]);
} finally {
  await browser.close().catch(() => {});
  try { process.kill(-app.pid, "SIGTERM"); } catch {}
  for (let i = 0; i < 40 && app.exitCode === null && app.signalCode === null; i++) await sleep(250);
  if (app.exitCode === null && app.signalCode === null) { try { process.kill(-app.pid, "SIGKILL"); } catch {} }
  closeSync(logFd);
}
check("no console errors", !errors.length, errors[0] ? errors[0].replace(/\s+/g, " ").slice(0, 160) : "");
for (const r of results) console.log(`${r.ok ? "ok  " : "FAIL"} ${r.name}${r.detail ? ` (${r.detail})` : ""}`);
const failed = results.filter((r) => !r.ok).length;
if (failed) { console.error(`browser check failed: ${failed} of ${results.length} (app log: ${logPath})`); process.exit(1); }
console.log(`browser ok: ${results.length} checks`);
