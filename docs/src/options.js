(() => {
  const find = id => document.getElementById(id);
  const query = find('opt-filter'), scope = find('opt-scope'), platform = find('opt-platform');
  const controls = document.querySelector('.filters');
  const status = document.querySelector('.feedback');
  const groups = [...document.querySelectorAll('[data-group]')];
  const records = [...document.querySelectorAll('.record')].map(el => ({
    el, text: (el.querySelector('h2').textContent + ' ' + [...el.querySelectorAll('p')].map(p => p.textContent).join(' ')
      + ' ' + el.querySelector('.facts').textContent).toLowerCase()
  }));
  const filter = () => {
    const words = query.value.trim().toLowerCase().split(/\s+/);
    let n = 0;
    for (const { el, text } of records) {
      el.hidden = (scope.value && el.dataset.layer !== scope.value) ||
        !el.dataset.os.includes(platform.value) || !words.every(word => text.includes(word));
      if (!el.hidden) n++;
    }
    for (const group of groups) group.hidden = !group.querySelector('.record:not([hidden])');
    status.textContent = n ? n + ' of ' + records.length + ' entries' : 'No matches. Try a shorter name or reset the filters.';
  };
  function reset() {
    query.value = scope.value = platform.value = '';
    filter();
  }
  function followLink() {
    const heading = find(location.hash.slice(1));
    const item = heading?.closest('.record');
    if (!item) return;
    if (item.hidden) reset();
    item.open = true;
    requestAnimationFrame(() => item.scrollIntoView({block: 'start'}));
  }
  controls.hidden = false;
  controls.addEventListener('input', filter);
  find('opt-reset').onclick = () => { reset(); query.focus(); };
  window.addEventListener('hashchange', followLink);
  for (const button of document.querySelectorAll('.sample button')) {
    button.hidden = false;
    button.onclick = async () => {
      const code = button.previousElementSibling;
      try {
        await navigator.clipboard.writeText(code.textContent);
        button.textContent = 'Copied';
      } catch {
        const range = document.createRange();
        range.selectNodeContents(code);
        getSelection().removeAllRanges();
        getSelection().addRange(range);
        button.textContent = 'Selected';
      }
      setTimeout(() => { button.textContent = 'Copy'; }, 1400);
    };
  }
  filter();
  followLink();
})();
