// 의존성 없는 정적 사이트 생성기. guidebook/content/*.md -> guidebook/dist/*.html
import { readFileSync, readdirSync, writeFileSync, mkdirSync, rmSync, copyFileSync } from 'node:fs';
import { join, dirname } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const content = join(here, 'content');
const dist = join(here, 'dist');
const REPO = 'https://github.com/jhheo51-arch/salesforce-gtm/blob/main/';

const esc = (s) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const slug = (s) => s.trim().toLowerCase().replace(/[^\p{L}\p{N}]+/gu, '-').replace(/^-|-$/g, '');

// docs/... 링크는 GitHub 문서로, *.md 페이지 링크는 생성된 html로 바꾼다.
const link = (href) => {
  // 원문은 GitHub에서도 열리도록 저장소 상대 경로를 쓴다. 생성한 사이트에서는 GitHub 문서로 보낸다.
  if (href.startsWith('../../')) return REPO + href.slice(6);
  return href.replace(/\.md(#|$)/, '.html$1');
};
const inline = (s) =>
  s.split(/(`[^`]*`)/).map((part) => {
    if (part.startsWith('`')) return `<code>${esc(part.slice(1, -1))}</code>`;
    return esc(part)
      .replace(/\*\*([^*]+)\*\*/g, '<strong>$1</strong>')
      .replace(/\[([^\]]+)\]\(([^)\s]+)\)/g, (_, text, href) => `<a href="${link(href)}">${text}</a>`);
  }).join('');

function render(markdown) {
  const lines = markdown.split('\n');
  const out = [];
  const toc = [];
  let i = 0;
  const collect = (test) => {
    const rows = [];
    while (i < lines.length && test(lines[i])) rows.push(lines[i++]);
    return rows;
  };
  while (i < lines.length) {
    const line = lines[i];
    if (line.startsWith('```')) {
      const lang = line.slice(3).trim() || 'text';
      i++;
      const code = collect((l) => !l.startsWith('```'));
      i++;
      out.push(`<pre data-copy><code class="lang-${lang}">${esc(code.join('\n'))}</code></pre>`);
    } else if (/^#{1,3} /.test(line)) {
      const level = line.indexOf(' ');
      const text = line.slice(level + 1);
      const id = slug(text);
      if (level === 2) toc.push({ id, text });
      out.push(`<h${level} id="${id}">${inline(text)}</h${level}>`);
      i++;
    } else if (line.startsWith('|')) {
      const rows = collect((l) => l.startsWith('|')).map((r) => r.slice(1, -1).split('|').map((c) => c.trim()));
      const [head, , ...body] = rows;
      out.push(`<div class="table"><table><thead><tr>${head.map((c) => `<th scope="col">${inline(c)}</th>`).join('')}</tr></thead><tbody>${body.map((r) => `<tr>${r.map((c) => `<td>${inline(c)}</td>`).join('')}</tr>`).join('')}</tbody></table></div>`);
    } else if (/^(- |\d+\. )/.test(line)) {
      const ordered = /^\d/.test(line);
      const items = collect((l) => (ordered ? /^\d+\. /.test(l) : l.startsWith('- ')))
        .map((l) => l.replace(/^(- |\d+\. )/, ''))
        .map((l) => inline(l).replace(/^\[x\] /, '<span aria-label="완료">✅</span> ').replace(/^\[ \] /, '<span aria-label="미완료">⬜</span> ').replace(/^\[!\] /, '<span aria-label="차단">⛔</span> '));
      out.push(`<${ordered ? 'ol' : 'ul'}>${items.map((x) => `<li>${x}</li>`).join('')}</${ordered ? 'ol' : 'ul'}>`);
    } else if (line.trim() === '') {
      i++;
    } else {
      out.push(`<p>${inline(collect((l) => l.trim() !== '' && !/^(#{1,3} |```|\||- |\d+\. )/.test(l)).join(' '))}</p>`);
    }
  }
  return { body: out.join('\n'), toc };
}

const pages = readdirSync(content).filter((f) => f.endsWith('.md')).map((file) => {
  const raw = readFileSync(join(content, file), 'utf8').replace(/\r/g, '');
  const match = raw.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/);
  if (!match) throw new Error(`${file}: frontmatter missing`);
  const meta = Object.fromEntries(match[1].split('\n').map((l) => [l.slice(0, l.indexOf(':')), l.slice(l.indexOf(':') + 1).trim()]));
  return { file, name: file.replace('.md', '.html'), ...meta, order: Number(meta.order), ...render(match[2]), text: match[2] };
}).sort((a, b) => a.order - b.order);

const exercises = pages.filter((p) => /^0\d-/.test(p.file));
const badge = (status) => (status ? `<span class="status status-${status.toLowerCase().replaceAll(' ', '-')}">${status}</span>` : '');

rmSync(dist, { recursive: true, force: true });
mkdirSync(dist, { recursive: true });
for (const page of pages) {
  const index = exercises.indexOf(page);
  const prev = index > 0 ? exercises[index - 1] : null;
  const next = index >= 0 ? exercises[index + 1] : null;
  const nav = pages.map((p) => `<li><a href="${p.name}"${p === page ? ' aria-current="page"' : ''}><span>${esc(p.nav)}</span>${badge(p.status)}</a></li>`).join('');
  writeFileSync(join(dist, page.name), `<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(page.title)} · GTM 워크숍</title>
<link rel="stylesheet" href="style.css">
</head>
<body>
<a class="skip" href="#main">본문으로 건너뛰기</a>
<header>
  <a class="brand" href="index.html">GTM × Agentforce 워크숍</a>
  <div class="search"><label for="search" class="sr">검색</label><input id="search" type="search" placeholder="검색 ( / )" autocomplete="off"><ul id="results" aria-live="polite"></ul></div>
  <button id="theme" type="button" aria-label="라이트/다크 테마 전환">테마</button>
  <a href="${REPO}docs/GUIDEBOOK-SPEC.md">GitHub</a>
</header>
<div class="layout">
  <nav aria-label="차시"><details class="menu" open><summary>차시 목록</summary><ol>${nav}</ol></details></nav>
  <main id="main" tabindex="-1">
    <h1>${esc(page.title)}</h1>
    ${page.status ? `<p>상태: ${badge(page.status)} <small>마지막 확인 ${esc(page.checked)}</small></p>` : ''}
    ${page.toc.length > 1 ? `<details class="toc"><summary>이 페이지 목차</summary><ul>${page.toc.map((t) => `<li><a href="#${t.id}">${esc(t.text)}</a></li>`).join('')}</ul></details>` : ''}
${page.body}
    ${index >= 0 ? `<div class="pager">${prev ? `<a rel="prev" href="${prev.name}">← ${esc(prev.nav)}</a>` : '<span></span>'}${next ? `<a rel="next" href="${next.name}">${esc(next.nav)} →</a>` : '<span></span>'}</div>` : ''}
    <footer>모든 데이터는 합성이다. 이 문서는 Salesforce 공식 자료가 아니다.</footer>
  </main>
</div>
<script src="search-index.js"></script>
<script src="app.js"></script>
</body>
</html>
`);
}
writeFileSync(join(dist, 'search-index.js'),
  `window.SEARCH_INDEX=${JSON.stringify(pages.map((p) => ({ url: p.name, title: p.title, text: p.text.replace(/[`*#|\[\]()-]+/g, ' ').replace(/\s+/g, ' ') })))};\n`);
for (const asset of ['style.css', 'app.js']) copyFileSync(join(here, 'assets', asset), join(dist, asset));
console.log(`built ${pages.length} pages -> guidebook/dist`);
