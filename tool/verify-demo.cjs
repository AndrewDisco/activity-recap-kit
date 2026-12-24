// Smoke-test the generated, standalone page in CI.
const { chromium } = require('playwright-core');
const assert = require('node:assert/strict');
const fs = require('node:fs/promises');
const { pathToFileURL } = require('node:url');
const { resolve } = require('node:path');

async function main() {
  const browser = await chromium.launch({ channel: 'chrome', headless: true });
  try {
    const page = await browser.newPage({ viewport: {width: 375, height: 812} });
    const errors = [];
    page.on('pageerror', error => errors.push(error.message));
    await page.goto(pathToFileURL(resolve('docs/index.html')).href);
    await page.getByText(/1 \/ 4 · Books finished/).waitFor();
    await page.getByRole('button',{name:'Next card'}).click();
    await page.getByText(/2 \/ 4 · Time reading/).waitFor();
    await page.getByRole('spinbutton', {name:'Time reading'}).fill('');
    await page.getByText(/2 \/ 3 · Longest streak/).waitFor();
    const download = page.waitForEvent('download');
    await page.getByRole('button', {name:/Save PNG/}).click();
    const png = await fs.readFile(await (await download).path());
    assert.equal(png.subarray(1,4).toString(), 'PNG');
    assert.equal(png.readUInt32BE(16), 1080);
    assert.equal(png.readUInt32BE(20), 1440);
    await page.getByRole('spinbutton',{name:'Time reading'}).fill('126');
    await page.getByLabel('Favorite genre').fill('Science');
    await page.getByText(/4 \/ 4 · Favorite genre/).waitFor();
    await page.getByRole('button',{name:'Reset'}).click();
    const code = await page.locator('#code').inputValue();
    assert.ok(code.includes('RecapStories('));
    await page.getByRole('button', {name: 'Copy code'}).click();
    await page.locator('#copyStatus').filter({hasText:/Copied|selected/}).waitFor();
    if (await page.locator('.dx details[open]').count()) {
      await page.locator('.dx summary').click();
    }
    assert.deepEqual(errors, []);
    assert.ok(await page.evaluate(() =>
      document.documentElement.scrollWidth <= window.innerWidth));
    await page.setViewportSize({width: 1280, height: 850});
    await page.screenshot({path: 'activity-recap-kit-demo.png', fullPage:true});
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
