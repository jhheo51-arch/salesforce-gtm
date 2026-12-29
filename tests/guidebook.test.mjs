import test from 'node:test';
import assert from 'node:assert/strict';
import { execFileSync } from 'node:child_process';
import { readFileSync, readdirSync, existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';

const root = new URL('../', import.meta.url);
const dist = new URL('guidebook/dist/', root);
execFileSync(process.execPath, [fileURLToPath(new URL('guidebook/build.mjs', root))], { stdio: 'pipe' });

const pages = readdirSync(dist).filter((f) => f.endsWith('.html'));
const html = (f) => readFileSync(new URL(f, dist), 'utf8');
const exercises = pages.filter((f) => /^0[0-8]-/.test(f)).sort();
// 좌측 탐색의 배지가 아니라 페이지 자신의 상태 줄을 읽는다.
const statusOf = (page) => page.match(/<p>상태: <span class="status status-([a-z-]+)"/)?.[1];
const SECTIONS = ['무엇을 배우나', '완료 결과', '사전 조건', '안전 경계', '따라 하기', 'Claude 실행 프롬프트', '계획 검토 지점', '검증', '기대 결과와 증거', '문제 해결/복구', '완료 체크리스트'];

test('navigation has overview, preparation, exercises 0-8, handover and troubleshooting', () => {
  assert.equal(exercises.length, 9);
  for (const f of ['index.html', 'preparation.html', 'handover.html', 'troubleshooting.html']) assert.ok(pages.includes(f), f);
});

test('every exercise follows the common template with a copyable prompt and a valid status', () => {
  for (const f of exercises) {
    const page = html(f);
    let last = -1;
    for (const s of SECTIONS) {
      const at = page.indexOf(`>${s}</h2>`);
      assert.ok(at > last, `${f}: section missing or out of order: ${s}`);
      last = at;
    }
    assert.match(page, /<pre data-copy><code class="lang-prompt">/, `${f}: prompt block`);
    assert.ok(['not-started', 'in-progress', 'blocked', 'verified'].includes(statusOf(page)), f);
    assert.match(page, /A\d\d/, `${f}: acceptance id`);
  }
});

test('VERIFIED pages link runtime evidence and Slack chapters are not claimed as done', () => {
  for (const f of exercises) {
    const page = html(f);
    if (statusOf(page) === 'verified') assert.match(page, /href="[^"]*(docs\/evidence|IMPLEMENTATION-STATUS)/, f);
  }
  const chapter = (prefix) => statusOf(html(exercises.find((f) => f.startsWith(prefix))));
  assert.notEqual(chapter('05-'), 'verified'); // A17 PARTIAL: only the submission path ran in Slack
  assert.notEqual(chapter('06-'), 'verified'); // A19 PARTIAL: deployed to Slack, not yet invoked there
});

test('exercises link to previous and next in order', () => {
  exercises.forEach((f, i) => {
    if (i > 0) assert.ok(html(f).includes(`rel="prev" href="${exercises[i - 1]}"`), `${f} prev`);
    if (i < 8) assert.ok(html(f).includes(`rel="next" href="${exercises[i + 1]}"`), `${f} next`);
  });
});

test('all acceptance IDs and golden cases are covered', () => {
  const all = exercises.map(html).join('\n');
  for (let i = 1; i <= 20; i++) assert.ok(all.includes(`A${String(i).padStart(2, '0')}`), `A${i}`);
  for (let i = 1; i <= 12; i++) assert.ok(all.includes(`G${String(i).padStart(2, '0')}`), `G${i}`);
});

test('internal links and anchors resolve', () => {
  for (const f of pages) {
    for (const [, href] of html(f).matchAll(/href="([^"]+)"/g)) {
      if (/^(https?:|mailto:)/.test(href)) continue;
      const [path, anchor] = href.split('#');
      const target = new URL(path || f, dist);
      assert.ok(existsSync(target), `${f} -> ${href}`);
      if (anchor && target.pathname.endsWith('.html')) assert.ok(readFileSync(target, 'utf8').includes(`id="${decodeURIComponent(anchor)}"`), `${f} -> #${anchor}`);
    }
  }
});

test('search, theme, mobile and keyboard basics are present without external assets', () => {
  const index = readFileSync(new URL('search-index.js', dist), 'utf8');
  assert.match(index, /window\.SEARCH_INDEX/);
  for (const f of pages) {
    const page = html(f);
    assert.match(page, /<html lang="ko">/);
    assert.match(page, /name="viewport"/);
    assert.match(page, /href="#main"/);
    assert.match(page, /id="search"/);
    assert.match(page, /id="theme"/);
    assert.doesNotMatch(page, /<(script|link)[^>]+(src|href)="https?:/);
  }
});

test('guide never instructs bypassing approvals and carries no org secrets', () => {
  for (const f of pages) {
    const page = html(f);
    assert.doesNotMatch(page, /dangerously|--no-verify|access_token|frontdoor\.jsp|my\.salesforce\.com/);
  }
});

test('documented deploy commands run every GTM test class', async () => {
  const { readdir, readFile: read } = await import('node:fs/promises');
  const classes = await readdir(new URL('../force-app/main/default/classes/', import.meta.url));
  const tests = classes.filter((name) => name.endsWith('Test.cls')).map((name) => name.slice(0, -4));
  for (const path of ['docs/OPERATIONS.md', 'guidebook/content/02-data-model.md']) {
    const text = await read(new URL(`../${path}`, import.meta.url), 'utf8');
    const command = text.split('\n').find((line) => line.includes('-l RunSpecifiedTests'));
    assert.ok(command, `${path} has no deploy command`);
    for (const name of tests) assert.ok(command.includes(`-t ${name}`), `${path} is missing -t ${name}`);
  }
});

test('preparation steps work on a fresh clone', async () => {
  const { readFile: read } = await import('node:fs/promises');
  const text = await read(new URL('../guidebook/content/preparation.md', import.meta.url), 'utf8');
  assert.match(text, /^cd salesforce-gtm\r?$/m);
  // dist는 Git에 없으므로 빌드 없이 serve만 실행하면 404가 난다.
  assert.doesNotMatch(text, /^node guidebook\/serve\.mjs/m);
  assert.match(text, /^npm run guidebook:preview\r?$/m);
});

test('a beginner gets install steps, a glossary and a success example in every exercise', () => {
  const preparation = html('preparation.html');
  for (const step of ['OpenJS.NodeJS.LTS', 'Git.Git', '@salesforce/cli', 'developer.salesforce.com/signup', 'sf --version']) {
    assert.ok(preparation.includes(step), `preparation: ${step}`);
  }
  assert.ok(pages.includes('glossary.html'), 'glossary page');
  for (const term of ['Flow', 'Apex', '권한 세트', 'SOQL', 'Agentforce', 'check-only']) {
    assert.ok(html('glossary.html').includes(term), `glossary: ${term}`);
  }
  for (const f of exercises) assert.match(html(f), />성공하면 이렇게 보인다<\/h3>/, f);
});

test('the workshop is readable straight from GitHub and linked at the top of the README', () => {
  const content = new URL('guidebook/content/', root);
  const source = (f) => readFileSync(new URL(f, content), 'utf8');
  const sources = readdirSync(content).filter((f) => f.endsWith('.md'));
  for (const f of sources) {
    for (const [, href] of source(f).matchAll(/\]\(([^)\s#]+)/g)) {
      if (/^https?:/.test(href)) continue;
      assert.ok(existsSync(new URL(href, new URL(f, content))), `${f}: ${href} is broken on GitHub`);
    }
  }
  const readme = readFileSync(new URL('README.md', root), 'utf8');
  const top = readme.slice(0, readme.indexOf('## 1분 요약'));
  assert.match(top, /## 워크숍 바로가기/);
  for (const f of sources) assert.ok(top.includes(`(guidebook/content/${f})`), `README shortcut: ${f}`);
});

test('the workshop is labelled by steps, not weeks', () => {
  for (const path of ['README.md', 'guidebook/content/index.md']) {
    assert.doesNotMatch(readFileSync(new URL(path, root), 'utf8'), /[1-4]주|주차/, path);
  }
});
