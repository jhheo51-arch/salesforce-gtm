// sf CLI 호출 도우미. 로그인 정보는 CLI 저장소에만 있고 여기서 읽거나 출력하지 않는다.
import { execFileSync } from 'node:child_process';
import { mkdtempSync, writeFileSync, rmSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';

export const orgArg = () => {
  const i = process.argv.indexOf('-o');
  return i > 0 ? process.argv[i + 1] : process.env.GTM_ORG;
};

export function sf(args, org) {
  const all = [...args, '--json', ...(org ? ['-o', org] : [])];
  const quoted = all.map((a) => (/[\s"&|<>^()]/.test(a) ? `"${a.replaceAll('"', '\\"')}"` : a));
  let out;
  try {
    out = execFileSync('sf', quoted, { encoding: 'utf8', shell: true, stdio: ['ignore', 'pipe', 'ignore'], maxBuffer: 1 << 26 });
  } catch (e) {
    out = e.stdout;
  }
  const json = JSON.parse(out);
  if (json.status !== 0 && !json.result) throw new Error(json.message);
  return json;
}

export function apex(org, code) {
  const dir = mkdtempSync(join(tmpdir(), 'gtm-'));
  const file = join(dir, 'run.apex');
  writeFileSync(file, code);
  try {
    const json = sf(['apex', 'run', '-f', file], org);
    const r = json.result ?? json.data;
    if (json.status !== 0 || r?.success === false) throw new Error(r?.exceptionMessage || r?.compileProblem || json.message);
    return (r.logs || '').split('\n').filter((l) => l.includes('|USER_DEBUG|')).map((l) => l.split('|DEBUG|')[1]);
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
}

export const query = (org, soql) => sf(['data', 'query', '-q', soql.replace(/\s+/g, ' ')], org).result.records;
