const { execFileSync } = require("child_process");
const fs = require("fs");
const path = require("path");

async function main() {
  const puppeteer = require("puppeteer-core");
  const chrome = "C:\\Program Files\\Google\\Chrome\\Application\\chrome.exe";
  const out = path.join(__dirname, "output", "Cursos_Internacionales_USC_2026.pdf");
  fs.mkdirSync(path.dirname(out), { recursive: true });

  const browser = await puppeteer.launch({
    executablePath: chrome,
    headless: "new",
    args: ["--no-sandbox", "--disable-gpu", "--allow-file-access-from-files"],
  });
  const page = await browser.newPage();
  await page.goto("http://127.0.0.1:8766/brochure.html", {
    waitUntil: "networkidle0",
    timeout: 60000,
  });
  await page.evaluateHandle("document.fonts.ready");
  await new Promise((r) => setTimeout(r, 1500));
  await page.pdf({
    path: out,
    width: "594mm",
    height: "210mm",
    printBackground: true,
    preferCSSPageSize: true,
    margin: { top: "0", right: "0", bottom: "0", left: "0" },
  });
  await browser.close();
  const st = fs.statSync(out);
  console.log("Wrote", out, st.size);
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
