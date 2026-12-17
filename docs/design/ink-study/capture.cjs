// Run from the workspace root. Requests for the site resolve to local build
// files; neither the comparison nor its captures need a running server.
const assert = require('node:assert/strict');
const path = require('node:path');
const {pathToFileURL} = require('node:url');
const {chromium} = require('playwright');

const notebook = process.argv[2] === '--notebook';
const output = notebook ? '.screenshots/notebook' : '.screenshots/directions';
const study = process.argv[2] === '--study';
const site = path.resolve((notebook ? process.argv[3] : process.argv[2]) || 'apps/skribble_site/build/web');

async function captureHomepage(page, name) {
  await page.route('**/*', route => {
    const url = new URL(route.request().url());
    if (url.origin !== 'https://skribble.test') return route.abort();
    return route.fulfill({path: path.join(site, url.pathname.slice(1) || 'index.html')});
  });
  await page.goto('https://skribble.test/');
  await page.evaluate(() => document.fonts.ready);
  await page.screenshot({path: output + '/site-' + name + '.png'});
}

// Use a real click and keyboard input, then turn the guide in mid-air. A
// screen-space sample catches a replay or a jump on a rotated notebook.
async function checkFlight(page) {
  const tasks = page.locator('.note-tasks input');
  const guide = page.locator('.notebook .skribble-butterfly');
  const sample = () => guide.evaluate(svg => {
    const body = svg.querySelector('.skribble-flight');
    const point = new DOMPoint(50, 53).matrixTransform(body.getScreenCTM());
    return {x: point.x, y: point.y, flying: body.hasAttribute('transform')};
  });
  const land = () => page.waitForFunction(() =>
    !document.querySelector('.notebook .skribble-flight').hasAttribute('transform'));
  await page.emulateMedia({reducedMotion: 'no-preference'});
  await page.locator('.note-tasks').evaluate(el => el.scrollIntoView({block: 'center', behavior: 'instant'}));
  await tasks.nth(1).focus();
  const original = await guide.elementHandle();
  const start = await sample();
  await page.keyboard.press('Space');
  await page.waitForTimeout(160);
  const down = await sample();
  assert(down.flying && down.y > start.y && down.x < start.x);
  assert(await tasks.nth(1).evaluate(el => el === document.activeElement));
  const jump = await page.evaluate(() => {
    const position = () => new DOMPoint(50, 53).matrixTransform(
      document.querySelector('.notebook .skribble-flight').getScreenCTM());
    const before = position();
    document.querySelector('.note-tasks input').click();
    const after = position();
    return Math.hypot(before.x - after.x, before.y - after.y);
  });
  assert(jump < 1, 'redirect jumped ' + jump + 'px');
  await land();
  assert((await sample()).y < start.y);
  assert(await original.evaluate(el => el === document.querySelector('.notebook .skribble-butterfly')));
  await tasks.first().evaluate(el => el.click());
  await page.emulateMedia({reducedMotion: 'reduce'});
  await land();
  await tasks.last().evaluate(el => el.click());
  assert.equal(await page.locator('.note-count').textContent(), '3/3');
  assert.equal(await page.locator('.note-head .skribble-butterfly').count(), 1);
  assert(!(await sample()).flying);
  assert.equal(await page.locator('.note-paper [aria-current]').count(), 0);
  assert.equal(await page.locator('.notebook .skribble-butterfly > path').count(), 0);
}

async function checkInk(page) {
  const readings = await page.evaluate(() => {
    const ctx = document.createElement('canvas').getContext('2d', {willReadFrequently: true});
    function luminance(selector, property) {
      ctx.fillStyle = getComputedStyle(document.querySelector(selector))[property];
      ctx.fillRect(0, 0, 1, 1);
      const rgb = ctx.getImageData(0, 0, 1, 1).data.slice(0, 3);
      const [r, g, b] = Array.from(rgb, byte => {
        const v = byte / 255;
        return v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
      });
      return 0.2126 * r + 0.7152 * g + 0.0722 * b;
    }
    const paper = luminance('#demo', 'backgroundColor');
    const ratio = (ink, base = paper) => (Math.max(ink, base) + 0.05) / (Math.min(ink, base) + 0.05);
    const primary = '.after .skribble-button--primary';
    return {
      rule: ratio(luminance('.after .skribble-divider .skribble-ink-outline', 'stroke')),
      secondary: ratio(luminance('.after .skribble-button--secondary .skribble-ink-outline', 'stroke')),
      ink: ratio(luminance('#demo', 'color')),
      label: ratio(luminance(primary, 'color'), luminance(primary + ' .skribble-ink-solid', 'fill')),
    };
  });
  console.log('Contrast', readings);
  assert(readings.rule >= 3 && readings.secondary >= 3);
  assert(readings.ink >= 4.5 && readings.label >= 4.5);
}

async function compare(page, name, mode) {
  await page.goto(pathToFileURL(path.join(__dirname, 'build/index.html')).href);
  if (mode === 'dark') await page.click('#night');
  for (const look of ['current', 'notebook', 'cut', 'type']) {
    await page.click('button[data-look="' + look + '"]');
    for (const view of ['home', 'plan', 'lines']) {
      await page.click('button[data-page="' + view + '"]');
      await page.evaluate(() => document.fonts.ready);
      assert(await page.evaluate(() => document.documentElement.scrollWidth <= innerWidth));
      if (look === 'notebook' && view === 'lines') await checkInk(page);
      if (view === 'plan') {
        const rows = await page.evaluate(() => {
          const list = document.querySelector('.itinerary');
          const end = list.getBoundingClientRect().bottom;
          return [...list.querySelectorAll('.stop')].filter(row => row.getBoundingClientRect().bottom <= end).length;
        });
        console.log(name, look, rows, 'complete stops');
        await page.locator('#size').evaluate((select, width) => {
          select.value = String(width);
          select.dispatchEvent(new Event('change'));
        }, page.viewportSize().width);
        assert.equal(await page.locator('#chart .selected b').textContent(), rows + ' of 8');
      }
      await page.screenshot({path: output + '/' + look + '-' + name + '-' + view + '.png', fullPage: true});
    }
  }
  await page.click('button[data-look="notebook"]');
  for (const pen of ['uniform', 'fine', 'ink', 'brush']) {
    const button = page.locator('button[data-pen="' + pen + '"]');
    await button.click();
    assert.equal(await page.locator('.zoom path').getAttribute('d'), await button.locator('path').getAttribute('d'));
  }
  await page.click('button[data-page="home"]');
  await page.locator('.todo.next input').focus();
  await page.keyboard.press('Space');
  assert.equal(await page.locator('.todo.next span').textContent(), 'Call grandma back');
  assert(await page.evaluate(() => document.activeElement === document.querySelectorAll('.todo input')[1]));
  await page.click('.guide-choice input');
  assert.equal(await page.locator('.skribble-guide:visible').count(), 0);
  await page.click('.guide-choice input');
  await page.click('button[data-page="plan"]');
  assert.equal(await page.evaluate(() => document.getAnimations().length), 0);
  await page.emulateMedia({reducedMotion: 'no-preference'});
  if (await page.evaluate(() => CSS.supports('animation-timeline: view()'))) {
    const arrow = page.locator('.stop:nth-child(4) .skribble-trail path').first();
    const offset = () => arrow.evaluate(el => parseFloat(getComputedStyle(el).strokeDashoffset));
    await page.waitForFunction(() => document.getAnimations().some(a => a.animationName === 'skribble-trace'));
    const start = await offset();
    await page.locator('.itinerary').evaluate(el => { el.scrollTop = 180; });
    await page.waitForFunction(before => {
      const path = document.querySelector('.stop:nth-child(4) .skribble-trail path');
      return parseFloat(getComputedStyle(path).strokeDashoffset) < before;
    }, start);
  }
  await page.emulateMedia({reducedMotion: 'reduce'});
  await page.click('#jump');
  assert(await page.locator('.stop.next summary').evaluate(el => el === document.activeElement));
  await page.click('button[data-day="2"]');
  assert.equal(await page.locator('.stop:visible').count(), 3);
  assert.equal(await page.evaluate(() => document.getAnimations().length), 0);
}

async function main() {
  const browser = await chromium.launch({executablePath: process.env.CHROMIUM});
  try {
    for (const colorScheme of ['light', 'dark']) {
      for (const width of study ? [390, 712, 1280] : [390, 1280]) {
        const page = await browser.newPage({
          colorScheme,
          reducedMotion: 'reduce',
          viewport: {width, height: width === 390 ? 844 : 860},
        });
        const errors = [];
        page.on('pageerror', error => errors.push(error.message));
        const name = width + '-' + colorScheme;
        if (study) await compare(page, name, colorScheme);
        else await captureHomepage(page, name);
        if (notebook) await checkFlight(page);
        assert.deepEqual(errors, []);
        await page.close();
      }
    }
  } finally {
    await browser.close();
  }
}

main().catch(error => {
  console.error(error);
  process.exitCode = 1;
});
