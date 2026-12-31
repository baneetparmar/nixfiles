(() => {
  const id = name => document.getElementById(name);
  const all = (selector, parent = document) => [...parent.querySelectorAll(selector)];
  const panels = all('main > section');
  const options = all('.record');
  const words = query => query.trim().toLowerCase().split(/\s+/);
  const includes = (text, terms) => terms.every(word => text.includes(word));
  const searchText = el => el.textContent.toLowerCase().replace(/\s+/g, ' ');
  const catalogue = options.map(el => [el, searchText(el)]);
  const filters = id('filters');
  const show = (el, state) => el.hidden = !state;

  function filter() {
    const terms = words(id('query').value);
    const arch = id('arch').value;
    const system = id('system').value;
    const scope = id('scope').value;
    const preset = id('preset').value;
    let total = 0;
    for (const [el, text] of catalogue) {
      const targets = el.dataset.targets.split(' ');
      const matches = targets.some(t =>
        (!arch || t.startsWith(arch + '-')) && (!system || t.endsWith('-' + system))
        && (!preset || el.dataset.paths.split(' ').includes(t + '/' + preset)))
        && (!scope || el.dataset.scope === scope)
        && includes(text, terms);
      show(el, matches);
      if (matches) total++;
    }
    id('count').textContent = total ? total + ' / ' + options.length + ' options' : 'No matches. Reset filters or change the search.';
  }
  filters.oninput = filter;
  filters.onchange = filter;
  filters.querySelector('button').onclick = () => { filters.reset(); filter(); };
  filters.onsubmit = e => e.preventDefault();
  for (const mode of ['list', 'grid']) {
    id(mode).onclick = () => {
      id('records').classList.toggle('grid', mode === 'grid');
      for (const key of ['list','grid']) id(key).setAttribute('aria-pressed', key === mode);
    };
  }

  // The same generated option body also drives the host inspector.
  function inspect(link) {
    if (!link) return;
    const item = id(link.hash.slice(1));
    const trace = id('trace');
    all('.tree .selected').forEach(el => el.classList.remove('selected'));
    link.classList.add('selected');
    const label = document.createElement('small');
    label.textContent = 'Selected module / ' + item.querySelector('summary small').textContent;
    const heading = document.createElement('h2');
    heading.textContent = item.querySelector('summary b').textContent.replace(/^custom\.|\.enable$/g, '');
    const open = document.createElement('a');
    open.href = link.hash;
    open.className = 'dark';
    open.textContent = 'View option ↗';
    const body = item.querySelector('.body').cloneNode(true);
    body.querySelector('pre')?.remove();
    const path = [];
    for (let li = link.closest('li'); li; li = li.parentElement.closest('li')) {
      const name = li.querySelector(':scope > details > summary, :scope > .edge');
      if (name) path.unshift(name.textContent);
    }
    const crumb = document.createElement('small');
    crumb.className = 'crumb';
    crumb.textContent = path.join(' → ');
    trace.replaceChildren(label, heading, crumb, body, open);
  }

  const hosts = all('.hostbar button');
  function selectHost(btn) {
    const tree = id(btn.getAttribute('aria-controls'));
    hosts.forEach(b => b.setAttribute('aria-pressed', btn === b));
    all('.tree').forEach(t => show(t, t === tree));
    inspect(tree.querySelector('a[href*="desktops.niri.enable"]') || tree.querySelector('a[href^="#"]'));
    if (!tree.querySelector('a[href^="#"]')) id('trace').textContent = 'No preset selected.';
    updateExpand();
  }
  function updateExpand() {
    id('expand').textContent = document.querySelector('.tree:not([hidden]) details:not([open])')
      ? 'Expand all +' : 'Collapse all −';
  }
  id('expand').onclick = () => {
    const nodes = all('.tree:not([hidden]) details');
    const expand = nodes.some(d => !d.open);
    nodes.forEach(d => d.open = expand);
    updateExpand();
  };
  all('.tree details').forEach(d => d.ontoggle = updateExpand);
  hosts.forEach(b => b.onclick = () => selectHost(b));
  if (hosts.length) selectHost(hosts[0]);
  all('.tree a[href^="#"]').forEach(link => link.onclick = e => {
    if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return;
    e.preventDefault();
    inspect(link);
    if (matchMedia('(max-width: 760px)').matches) id('trace').scrollIntoView();
  });

  const helpers = all('.functions h2').map(h => {
    const block = document.createElement('div');
    h.before(block);
    do { block.append(block.nextElementSibling); }
    while (block.nextElementSibling && block.nextElementSibling.tagName !== 'H2');
    return [block, searchText(block)];
  });
  id('helper-search').oninput = e => {
    const terms = words(e.target.value);
    let n = 0;
    for (const [el, text] of helpers) {
      const match = includes(text, terms);
      if (match) n++;
      show(el, match);
    }
    id('helper-count').textContent = n ? n + ' helpers' : 'No helpers found';
  };
  all('pre').forEach(pre => {
    const button = document.createElement('button');
    const code = pre.querySelector('code');
    button.textContent = 'Copy';
    button.onclick = async () => {
      try {
        await navigator.clipboard.writeText(code.textContent.trim());
        button.textContent = 'Copied';
      } catch {
        const range = document.createRange();
        range.selectNodeContents(code);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.textContent = 'Selected';
      }
      setTimeout(() => button.textContent = 'Copy', 1600);
    };
    pre.append(button);
  });

  function route() {
    const target = id(location.hash.slice(1));
    const page = target?.closest('main > section') || panels[0];
    panels.forEach(el => show(el, el === page));
    all('nav a').forEach(a => a.setAttribute('aria-current', a.hash === '#' + page.id ? 'page' : 'false'));
    document.title = page.dataset.title + ' — Nixfiles';
    if (target?.matches('.record')) {
      if (target.hidden) { filters.reset(); filter(); }
      target.open = true;
    }
    if (target && target !== page) target.scrollIntoView();
    else window.scrollTo(0,0);
  }
  window.addEventListener('hashchange', route);
  document.addEventListener('click', e => {
    const a = e.target.closest('a');
    if (a && !e.defaultPrevented && a.hash && a.hash === location.hash) route();
  });
  id('top').onclick = () => window.scrollTo(0,0);
  function clock() {
    const t = new Date();
    document.querySelector('time').textContent = t.toISOString().slice(11,19) + ' UTC';
  }
  clock();
  setInterval(clock,1000);
  filter();
  route();
  document.body.classList.add('ready');
})();
