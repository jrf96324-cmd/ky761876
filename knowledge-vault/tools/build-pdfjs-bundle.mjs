// 把 pdf.js（含中文字碼表）打包成單一 vendor/pdfjs-bundle.js，讓 PDF 匯入在離線、file:// 單機版也能用
// 用法：node knowledge-vault/tools/build-pdfjs-bundle.mjs
import fs from "node:fs";
import path from "node:path";
import { fileURLToPath } from "node:url";
const here = path.dirname(fileURLToPath(import.meta.url));
const pkg = path.join(here, "..", "..", "node_modules", "pdfjs-dist");
const { version } = JSON.parse(fs.readFileSync(path.join(pkg, "package.json"), "utf8"));
const cmaps = {};
for (const f of fs.readdirSync(path.join(pkg, "cmaps"))) if (f.endsWith(".bcmap")) cmaps[f.replace(/\.bcmap$/, "")] = fs.readFileSync(path.join(pkg, "cmaps", f)).toString("base64");
const out = `/* pdf.js ${version} (Apache-2.0, Mozilla) — 離線打包 */\nwindow.PDFJS_BUNDLE = ${JSON.stringify({
  version,
  lib: fs.readFileSync(path.join(pkg, "build", "pdf.min.mjs"), "utf8"),
  worker: fs.readFileSync(path.join(pkg, "build", "pdf.worker.min.mjs"), "utf8"),
  cmaps
})};\n`;
fs.writeFileSync(path.join(here, "..", "vendor", "pdfjs-bundle.js"), out);
console.log(`pdfjs-bundle.js ${version}：${(out.length / 1048576).toFixed(1)} MB，字碼表 ${Object.keys(cmaps).length} 個`);
