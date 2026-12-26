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
    await page.goto(pathToFileURL(resolve('docs/index.html')).href + '?lang=en');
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
    // 見本とコピー用コードが同じデザイン・サイズを使うことを確認する。
    const styles = ['colorful', 'minimal', 'elegant', 'neon', 'corporate', 'japanese',
      'sunset', 'ocean', 'ticket', 'midnight', 'botanical', 'retro'];
    const backgrounds = new Set();
    for (const [i, style] of styles.entries()) {
      const height = [1440, 1920, 1080][i % 3];
      // Chromium may block repeated downloads from a single page. Each preset
      // has its own context so the test still exercises the real Save PNG button.
      const preset = await browser.newPage({ viewport: {width: 375, height: 812} });
      try {
        preset.on('pageerror', error => errors.push(error.message));
        await preset.goto(pathToFileURL(resolve('docs/index.html')).href + '?lang=en');
        await preset.getByText(/1 \/ 4 · Books finished/).waitFor();
        await preset.selectOption('#look', style);
        await preset.selectOption('#shape', String(height));
        const source = await preset.locator('#code').inputValue();
        assert.ok(source.includes('template: RecapTemplate.' + style + ','));
        assert.ok(source.includes('exportSize: const Size(1080, ' + height + ')'));
        assert.ok(await preset.locator('#lookHelp').textContent());
        const download = preset.waitForEvent('download');
        await preset.getByRole('button', {name:/Save PNG/}).click();
        const png = await fs.readFile(await (await download).path());
        assert.equal(png.subarray(1,4).toString(), 'PNG');
        assert.equal(png.readUInt32BE(16), 1080);
        assert.equal(png.readUInt32BE(20), height);
        backgrounds.add(await preset.locator('#art').evaluate(canvas =>
          canvas.getContext('2d').getImageData(10, 300, 1, 1).data.join(',')));
      } finally {
        await preset.close();
      }
    }
    assert.equal(backgrounds.size, styles.length);
    // タイトル中の記号をDartの式にせず、配色・グラフと一緒に出力する。
    await page.selectOption('#look', 'custom');
    await page.fill('#brand', 'Book $Club');
    await page.fill('#frameColor', '#113355');
    await page.selectOption('#chart', 'line');
    const custom = await page.locator('#code').inputValue();
    assert.ok(custom.includes('class ClubCard extends StatelessWidget'));
    assert.ok(custom.includes('Book \\$Club'));
    assert.ok(custom.includes('onPrimary: Color(0xff113355)'));
    assert.ok(custom.includes('chart: RecapChart.line'));
    assert.equal(await page.locator('#art').evaluate(canvas =>
      canvas.getContext('2d').getImageData(5, 5, 1, 1).data.join(',')), '17,51,85,255');
    await page.selectOption('#look', 'ocean');
    await page.selectOption('#chart', 'none');
    assert.ok((await page.locator('#code').inputValue()).includes('chart: RecapChart.none'));
    await page.getByRole('button',{name:'Reset'}).click();
    const code = await page.locator('#code').inputValue();
    assert.equal(await page.locator('#brand').inputValue(), 'PAGE CLUB');
    assert.equal(await page.locator('#chart').inputValue(), '');
    assert.ok(!code.includes('ClubCard'));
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
    // 操作後のスクロール位置でプレビューが追従したまま撮影されるのを防ぐ。
    await page.evaluate(() => window.scrollTo(0, 0));
    await page.screenshot({path: 'activity-recap-kit-demo.png', fullPage:true});
    await page.goto(pathToFileURL(resolve('docs/index.html')).href + '?lang=ja');
    await page.getByRole('combobox', {name:'デザイン', exact:true}).selectOption({label:'星空'});
    assert.match(await page.locator('#lookHelp').textContent(), /折れ線/);
    assert.match(await page.locator('#code').inputValue(), /RecapTemplate\.midnight/);
    assert.deepEqual(errors, []);
  } finally {
    await browser.close();
  }
}

main().catch(error => { console.error(error); process.exitCode = 1; });
