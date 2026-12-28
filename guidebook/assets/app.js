'use strict';
const root = document.documentElement;
const stored = (() => { try { return localStorage.getItem('theme'); } catch { return null; } })();
root.dataset.theme = stored || (matchMedia('(prefers-color-scheme: dark)').matches ? 'dark' : 'light');
document.getElementById('theme').addEventListener('click', () => {
  root.dataset.theme = root.dataset.theme === 'dark' ? 'light' : 'dark';
  try { localStorage.setItem('theme', root.dataset.theme); } catch {}
});
if (matchMedia('(max-width: 760px)').matches) document.querySelector('.menu').open = false;

const input = document.getElementById('search');
const results = document.getElementById('results');
input.addEventListener('input', () => {
  const q = input.value.trim().toLowerCase();
  results.replaceChildren();
  if (!q) return;
  const hits = window.SEARCH_INDEX.filter((p) => (p.title + ' ' + p.text).toLowerCase().includes(q)).slice(0, 8);
  for (const hit of hits.length ? hits : [null]) {
    const li = document.createElement('li');
    if (!hit) li.textContent = '검색 결과 없음';
    else {
      const a = document.createElement('a');
      a.href = hit.url;
      a.textContent = hit.title;
      const at = hit.text.toLowerCase().indexOf(q);
      const snippet = document.createElement('div');
      snippet.textContent = at < 0 ? '' : '… ' + hit.text.slice(Math.max(0, at - 30), at + 60) + ' …';
      li.append(a, snippet);
    }
    results.append(li);
  }
});
input.addEventListener('keydown', (e) => {
  if (e.key === 'Enter') results.querySelector('a')?.click();
  if (e.key === 'Escape') { input.value = ''; results.replaceChildren(); }
});
document.addEventListener('keydown', (e) => {
  if (e.key === '/' && !/INPUT|TEXTAREA/.test(document.activeElement.tagName)) { e.preventDefault(); input.focus(); }
});

for (const pre of document.querySelectorAll('pre[data-copy]')) {
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'copy';
  button.textContent = '복사';
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(pre.querySelector('code').textContent);
      button.textContent = '복사됨';
    } catch {
      const range = document.createRange();
      range.selectNodeContents(pre.querySelector('code'));
      getSelection().removeAllRanges();
      getSelection().addRange(range);
      button.textContent = '선택됨 (Ctrl+C)';
    }
    setTimeout(() => (button.textContent = '복사'), 2000);
  });
  pre.append(button);
}
