const $ = selector => document.querySelector(selector);
const all = selector => Array.from(document.querySelectorAll(selector));
const study = $('#study');
const state = study.dataset;
const reduced = matchMedia('(prefers-reduced-motion: reduce)');
const clone = selector => $(selector).content.firstElementChild.cloneNode(true);
const directions = {
  current: [
    'The former homepage, captured before the restyle. The marker sets the headline apart, but the install box, buttons and phone all pull at your eye.',
    'An example using the original uniform outlines and sunny washes. The same pen and lettering repeat on each stop. Try finding the next unchecked one.',
    'The original width applies to cards, dividers and buttons. Drag the slider to see why changing just that value moves everything together.',
  ],
  notebook: [
    'Tick “Water the cactus” to move the butterfly. Hand lettering gives the headline a voice. Plain skribble Noto keeps the checklist easy to scan. Untick an earlier task to guide it back up.',
    'Follow the route. Scroll inside the itinerary, open a stop for details or tick it off. The arrow connects stops and the butterfly marks the next open one.',
    'Thin rules group information, a stronger line marks a control, and the primary keeps full ink. Tab through the buttons to see a separate focus ring.',
  ],
  cut: [
    'Colour carries the edges. An offset sheet gives the list depth. Compare the cheerful shapes here with the space they take up in the planner.',
    'Colour groups each day. The extra space makes this good for a short agenda. Compare how many stops you can see at once.',
    'The card and primary action lose their outlines. A solid shadow anchors the action. This is an experimental style over the same components.',
  ],
  type: [
    'A lighter alternative. A serif headline, straight rules and a single butterfly leave room for longer copy. It gives up some of the character of the other two.',
    'The times and names line up like a timetable. Small marks identify state. There’s no moving path competing with the details.',
    'Geometry replaces sketching. The thin lines anchor the layout, while the primary button relies on colour. The focus ring still sits outside it.',
  ],
};

function mark(group, value) {
  for (const item of all('button[data-' + group + ']')) {
    item.setAttribute('aria-pressed', item.dataset[group] === value);
  }
}

function refresh() {
  const {page, look} = state;
  const current = look === 'current';
  const capture = current && page === 'home' && $('#original img');
  $('#original').style.display = capture ? 'block' : 'none';
  for (const section of all('#demo > section')) section.hidden = section.id !== page || !!capture;
  const name = $('button[data-look="' + look + '"]').textContent;
  $('#other').textContent = current ? 'Custom width' : name;
  $('#what').textContent = name + '  /  ' + $('button[data-page="' + page + '"]').textContent + '.';
  $('#why').textContent = current && page === 'home' && !capture
    ? 'A reconstruction using Jaspr components. For the complete homepage, include the local captures when building this study.'
    : directions[look][['home','plan','lines'].indexOf(page)];
  $('.guide-choice').hidden = current || page === 'lines';
  $('.capacity').hidden = page !== 'plan';
  if (page === 'plan') compareRows();
  $('#replay').disabled = $('.guide-choice').hidden || study.classList.contains('without-guides')
    || study.classList.contains('still') || !$('#demo section:not([hidden]) .next');
  $('#motion').disabled = reduced.matches;
  mark('page', page);
  mark('look', look);
  showWeight();
}

function setMotion() {
  const still = reduced.matches || $('#motion').getAttribute('aria-pressed') === 'true';
  study.classList.toggle('still', still);
  if (still) for (const guide of all('.skribble-butterfly')) {
    moveSkribbleGuide(guide, guide.parentNode, false);
  }
  $('#motion').title = reduced.matches ? 'Following system motion preference' : still ? 'Enable motion' : 'Reduce motion';
  refresh();
}
reduced.addEventListener('change', setMotion);
$('.guide-choice input').onchange = e => {
  study.classList.toggle('without-guides', !e.target.checked);
  refresh();
};
$('#night').onclick = e => {
  state.mode = state.mode === 'light' ? 'dark' : 'light';
  e.currentTarget.setAttribute('aria-pressed', state.mode === 'dark');
};
$('#motion').onclick = e => {
  const button = e.currentTarget;
  button.setAttribute('aria-pressed', button.getAttribute('aria-pressed') !== 'true');
  setMotion();
};
$('#replay').onclick = () => {
  for (const guide of all('#demo section:not([hidden]) .skribble-guide')) {
    if (guide.matches('.skribble-butterfly')) {
      moveSkribbleGuide(guide, guide.parentNode, false);
      guide.classList.remove('skribble-guided');
    } else {
      guide.replaceWith(guide.cloneNode(true));
    }
  }
  if (state.page === 'plan') jump(false);
};
for (const button of all('button[data-page],button[data-look]')) {
  button.onclick = () => {
    Object.assign(state, button.dataset);
    refresh();
  };
}

$('#copy').onclick = async () => {
  const command = $('#copy code');
  try {
    await navigator.clipboard.writeText(command.textContent.slice(2));
    $('#feedback').textContent = 'Copied';
  } catch {
    const range = document.createRange();
    range.selectNodeContents(command);
    range.setStart(command.firstChild, 2);
    getSelection().removeAllRanges();
    getSelection().addRange(range);
    $('#feedback').textContent = 'Command selected. Use Copy.';
  }
};

function pointAt(list, item) {
  const previous = list.querySelector('.next');
  if (previous === item) return;
  const guide = list.querySelector('.skribble-butterfly') || clone('#bug');
  if (!item) {
    previous?.classList.remove('next');
    guide.remove();
    return;
  }
  item.classList.add('next');
  // Measure the outgoing position before removing its anchor.
  moveSkribbleGuide(guide, item, !study.classList.contains('still'));
  previous?.classList.remove('next');
}
function updateTasks() {
  const done = all('.todo :checked').length;
  $('#count').textContent = done + '/3';
  $('#meter').value = done;
  $('#hint').textContent = ['Try a checkbox','Try a checkbox','One to go!','All done!'][done];
  const next = $('.todo input:not(:checked)')?.parentElement;
  pointAt($('#tasks'), next || $('.notehead'));
}
for (const [i, task] of ['Sketch the onboarding','Water the cactus','Call grandma back'].entries()) {
  const row = document.createElement('label');
  row.className = 'todo';
  row.innerHTML = '<input type="checkbox"><span></span>';
  row.firstChild.checked = i === 0;
  row.lastChild.textContent = task;
  $('#todos').append(row);
}
$('#todos').onchange = () => { updateTasks(); refresh(); };
updateTasks();

// Keep the native inputs mounted. Completing an item never moves keyboard focus.
const route = [
  ['08:15','Meet at Union Station','Ivy','Platform 4. Collect the group tickets from Ivy.'],
  ['09:40','Trailhead briefing','Luca','West gate. Pick up a printed map and check the route together.'],
  ['11:00','Juniper Ridge','Maya','Take the east fork. Meet Maya at the first lookout.'],
  ['12:30','Picnic by the lake','Sam','Lunch is at the long table beside the boathouse.'],
  ['16:00','Cabin check-in','Ivy','Collect the cabin keys from reception.'],
  ['07:30','Meadow walk','Sam','Bring the field guides for the morning bird count.'],
  ['10:00','Sketching workshop','Maya','Paper and pencils are waiting in the studio.'],
  ['14:20','Return train','Luca','Meet under the station clock ten minutes before departure.'],
];
for (const [i, [time, title, host, notes]] of route.entries()) {
  const li = document.createElement('li');
  li.className = 'stop';
  li.dataset.day = i < 5 ? '1' : '2';
  li.innerHTML = '<label><input type="checkbox"></label><time></time><details><summary><b></b><span></span></summary><p></p></details><span class="status"></span>';
  const input = li.querySelector('input');
  input.setAttribute('aria-label', 'Visited ' + title);
  input.checked = i < 2;
  li.querySelector('time').textContent = (i < 5 ? 'Sat ' : 'Sun ') + time;
  li.querySelector('b').textContent = title;
  li.querySelector('summary span').textContent = host;
  li.querySelector('p').textContent = notes;
  const box = $('#rows').content.children[i];
  const border = box.querySelector('svg');
  border.style.cssText = box.style.cssText;
  li.append(border, clone('#path'));
  $('#stops').append(li);
}
function updatePlan() {
  const day = $('.filters [aria-pressed="true"]').dataset.day;
  const visible = [];
  for (const stop of all('.stop')) {
    stop.hidden = day !== '0' && stop.dataset.day !== day;
    if (!stop.hidden) visible.push(stop);
    stop.querySelector('.status').textContent = stop.querySelector('input').checked ? 'Visited' : 'Planned';
    stop.querySelector('.skribble-trail').style.display = '';
  }
  visible.at(-1).querySelector('.skribble-trail').style.display = 'none';
  const next = visible.find(stop => !stop.querySelector('input').checked);
  pointAt($('#stops'), next);
  if (next) next.querySelector('.status').textContent = 'Next';
  $('#jump').disabled = !next;
  $('#upnext').textContent = next ? 'Up next · ' + next.querySelector('b').textContent : 'All stops visited' + (day === '0' ? '!' : ' for this day.');
  const n = all('.stop input:checked').length;
  $('#summary').textContent = n + ' of 8 stops visited';
  $('.tripstats progress').value = n;
}
function jump(focus = true) {
  const scroller = $('.itinerary');
  const target = $('.stop.next');
  if (!target) return;
  scroller.scrollTop += target.getBoundingClientRect().top - scroller.getBoundingClientRect().top - 42;
  if (focus) target.querySelector('summary').focus({preventScroll:true});
}
$('#jump').onclick = () => jump();
$('#stops').onchange = () => { updatePlan(); refresh(); };
$('#reset').onclick = () => {
  all('.stop input').forEach((input, i) => input.checked = i < 2);
  all('.stop details').forEach(details => details.open = false);
  $('.filters button').click();
};
for (const button of all('button[data-day]')) button.onclick = () => {
  mark('day', button.dataset.day);
  updatePlan();
  refresh();
  $('.itinerary').scrollTop = 0;
};
updatePlan();

// Recorded by capture.cjs with the same eight stops and all details closed.
const counts = {390: [3,4,3,4], 712: [3,5,3,6], 1280: [3,5,2,6]};
function compareRows() {
  const chart = $('#chart');
  chart.replaceChildren();
  all('button[data-look]').forEach((button, i) => {
    const row = document.createElement('div');
    const bar = document.createElement('b');
    const number = counts[$('#size').value][i];
    row.classList.toggle('selected', button.dataset.look === state.look);
    row.append(button.textContent + ' ', bar);
    bar.style.width = 100 * number / 8 + '%';
    bar.textContent = number + ' of 8';
    chart.append(row);
  });
}
$('#size').onchange = compareRows;

const penNotes = {
  uniform: 'Even all the way around. Use this when thickness must be predictable, especially on focus rings.',
  fine: 'A small swell with a tidy finish. Try this on compact controls and diagrams.',
  ink: 'A softer start and a lighter overlap. Use this for a note, a selected object or an illustration.',
  brush: 'Strong pressure and a fine lift. Save it for a single expressive mark, like the line under the headline.',
};
for (const button of all('[data-pen]')) button.onclick = () => {
  const pen = button.dataset.pen;
  mark('pen', pen);
  $('.zoom path').setAttribute('d', button.querySelector('path').getAttribute('d'));
  $('#pen-name').textContent = button.textContent;
  $('#pen-note').textContent = penNotes[pen];
};
$('[data-pen="brush"]').click();

for (const panel of all('.specimens > div')) {
  panel.append($('#parts').content.cloneNode(true));
  const label = panel.querySelector('.skribble-card').lastChild;
  panel.querySelector('.skribble-button--primary').onclick = () => label.textContent = 'Trip saved';
  panel.querySelector('.skribble-button--secondary').onclick = () => label.textContent = 'Your itinerary';
}
function showWeight() {
  const px = Number($('#weight').value);
  $('.after').style.setProperty('--skribble-stroke-width', px + 'px');
  $('.weight output').textContent = px + ' px';
  const widths = all('.after .skribble-ink:first-child .skribble-ink-outline');
  const actual = widths.map(p => getComputedStyle(p).strokeWidth);
  $('#detail').textContent = ['notebook','current'].includes(state.look)
    ? 'Card ' + actual[0] + '  ·  Rule ' + actual[1] + '  ·  Primary ' + actual[2] + '  ·  Secondary ' + actual[3]
    : 'The slider changes the rule. The buttons use solid shapes with no ink outline.';
}
$('#weight').oninput = showWeight;
setMotion();
