const assert = require('node:assert/strict');
const {readFileSync} = require('node:fs');
const {join} = require('node:path');
const {test} = require('node:test');
const {runInNewContext} = require('node:vm');

const code = readFileSync(join(__dirname, 'code.js'), 'utf8');
const label = (family = 'Noto Sans') => ({
  type: 'TEXT', textStyleId: '', fontName: {family, style: 'Regular'}, characters: 'Café, £12'
});
function editor() {
  const live = label();
  const archived = label();
  const styles = ['Display','Heading','Body','Label','Caption'].map(role => ({
    name: 'Skribble/' + role, fontName: {family: 'Noto Sans', style: 'Bold'}
  }));
  const names = ['✨ Start here','🎨 Foundations','📌 Brand','🌿 Flourishes','🧩 Buttons · Wired','🗂️ Archive · Buttons · Wired'];
  const pages = names.map(name => ({
    name, loadAsync: async () => {}, findAllWithCriteria: () =>
      name.includes('Archive') ? [archived] : name.includes('Buttons') ? [live] : []
  }));
  const api = {
    root: {children: pages}, command: 'notebook', currentPage: {selection: []},
    getLocalTextStylesAsync: async () => styles, loadFontAsync: async () => {}
  };
  const run = () => new Promise(resolve => {
    api.closePlugin = resolve;
    runInNewContext(code, {figma: api});
  });
  return {live, archived, styles, api, run};
}

test('updates five styles and the master once, without touching the archive', async () => {
  const {live, archived, styles, run} = editor();
  assert.match(await run(), /6 labels and styles/);
  for (const item of [...styles, live]) {
    assert.equal(item.fontName.family, 'Skribble Noto');
    assert.equal(item.fontName.style, 'Regular');
  }
  assert.equal(live.characters, 'Café, £12');
  assert.equal(archived.fontName.family, 'Noto Sans');
  assert.match(await run(), /No unstyled/);
});

test('a missing destination or source face leaves all styles and labels intact', async () => {
  for (const family of ['Skribble Noto', 'Noto Sans']) {
    const {api, styles, live, run} = editor();
    api.loadFontAsync = async font => { if (font.family === family) throw Error('unavailable'); };
    assert.match(await run(), /unavailable|Install SkribbleNoto/);
    for (const item of [...styles, live]) assert.equal(item.fontName.family, 'Noto Sans');
  }
});

test('selection skips styled, mixed, locked, inherited and unrelated lettering', async () => {
  const {api, run, styles} = editor();
  api.command = 'selection';
  const chosen = label();
  const skipped = [
    {...label(), textStyleId: 'S:other'}, {...label(), fontName: Symbol('mixed')},
    {...label(), parent: {locked: true}}, {...label(), parent: {type: 'INSTANCE'}}, label('Inter')
  ];
  const before = skipped.map(item => item.fontName);
  api.currentPage.selection = [{type:'FRAME', findAllWithCriteria: () => [chosen, ...skipped]}];
  await run();
  assert.equal(chosen.fontName.family, 'Skribble Noto');
  assert.deepEqual(skipped.map(item => item.fontName), before);
  assert.equal(styles[0].fontName.family, 'Noto Sans');
});

test('library command declines unrelated files', async () => {
  const {api, run, live} = editor();
  api.root.children.shift();
  assert.match(await run(), /Open the skribble Notebook library/);
  assert.equal(live.fontName.family, 'Noto Sans');
});
