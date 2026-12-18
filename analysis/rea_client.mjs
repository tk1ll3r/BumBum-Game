import { spawn } from 'node:child_process';
import readline from 'node:readline';
import fs from 'node:fs';

const jar = process.env.REA_JADX_MCP_JAR;
const apk = process.argv[2];
if (!jar || !apk) throw new Error('Usage: REA_JADX_MCP_JAR=... node rea_client.mjs APK [operation ...]');

const child = spawn(process.env.JAVA || 'java', ['-jar', jar], { stdio: ['pipe', 'pipe', 'inherit'] });
const lines = readline.createInterface({ input: child.stdout });
let nextId = 0;
const pending = new Map();
lines.on('line', (line) => {
  try {
    const msg = JSON.parse(line);
    if (msg.id != null && pending.has(msg.id)) {
      const p = pending.get(msg.id);
      pending.delete(msg.id);
      msg.error ? p.reject(msg.error) : p.resolve(msg.result);
    }
  } catch {}
});

function request(method, params = {}) {
  return new Promise((resolve, reject) => {
    const id = ++nextId;
    pending.set(id, { resolve, reject });
    child.stdin.write(JSON.stringify({ jsonrpc: '2.0', id, method, params }) + '\n');
  });
}

function toolText(result) {
  const block = (result?.content || []).find((x) => x.type === 'text');
  if (!block) return result;
  try { return JSON.parse(block.text); } catch { return block.text; }
}

async function call(name, args = {}) {
  return toolText(await request('tools/call', { name, arguments: args }));
}

await request('initialize', {
  protocolVersion: '2025-06-18',
  capabilities: {},
  clientInfo: { name: 'bum-bum-analysis', version: '1' },
});
child.stdin.write(JSON.stringify({ jsonrpc: '2.0', method: 'notifications/initialized' }) + '\n');
await call('load_apk', { path: fs.realpathSync(apk), threads: 1, code_cache_size: 128, resources: 'full' });

const op = process.argv[3] || 'status';
let result;
if (op === 'status') result = await call('status');
else if (op === 'app-info') result = await call('get_app_info');
else if (op === 'manifest') result = await call('get_android_manifest', process.argv[4] ? { section: process.argv[4], max_bytes: 200000 } : { max_bytes: 200000 });
else if (op === 'main') result = await call('get_main_activity_class');
else if (op === 'classes') result = await call('list_classes', { prefix: process.argv[4] || '', offset: 0, limit: Number(process.argv[5] || 5000) });
else if (op === 'summary') result = await call('get_class_summary', { class_name: process.argv[4] });
else if (op === 'source') result = await call('get_class_source', { class_name: process.argv[4], max_bytes: Number(process.argv[5] || 500000), smali_fallback: true });
else if (op === 'method') result = await call('get_method_body', { class_name: process.argv[4], method_name: process.argv[5], overload_index: Number(process.argv[6] || 0), max_bytes: Number(process.argv[7] || 200000), smali_fallback: true });
else if (op === 'search') result = await call('search_classes_by_keyword', { search_term: process.argv[4], search_in: process.argv[5] || 'class', package: process.argv[6] || undefined, count: Number(process.argv[7] || 100), max_scan: 0 });
else if (op === 'strings') result = await call('get_strings', { query: process.argv[4] || '', offset: 0, limit: Number(process.argv[5] || 5000) });
else if (op === 'resources') result = await call('list_resource_files', { prefix: process.argv[4] || '', offset: 0, limit: Number(process.argv[5] || 5000) });
else if (op === 'dump-prefix') {
  const prefix = process.argv[4] || '';
  const outDir = process.argv[5] || 'analysis/decompiled';
  const limit = Number(process.argv[6] || 5000);
  const listing = await call('list_classes', { prefix, offset: 0, limit });
  const classes = listing.items || listing.matches || [];
  fs.mkdirSync(outDir, { recursive: true });
  const manifest = [];
  for (const className of classes) {
    try {
      const source = await call('get_class_source', { class_name: className, max_bytes: 1000000, smali_fallback: true });
      const text = typeof source === 'string' ? source : (source.source || source.text || JSON.stringify(source, null, 2));
      const file = `${outDir}/${className.replaceAll('.', '/')}.java`;
      fs.mkdirSync(file.slice(0, file.lastIndexOf('/')), { recursive: true });
      fs.writeFileSync(file, text);
      manifest.push({ class_name: className, file, bytes: Buffer.byteLength(text) });
      console.error(`dumped ${className}`);
    } catch (e) {
      manifest.push({ class_name: className, error: String(e) });
      console.error(`failed ${className}: ${String(e)}`);
    }
  }
  result = { prefix, count: classes.length, manifest };
}
else if (op === 'dump-classes') {
  const outDir = process.argv[4] || 'analysis/decompiled';
  const classes = process.argv.slice(5);
  fs.mkdirSync(outDir, { recursive: true });
  const manifest = [];
  for (const className of classes) {
    try {
      const source = await call('get_class_source', { class_name: className, max_bytes: 1000000, smali_fallback: true });
      const text = typeof source === 'string' ? source : (source.source || source.text || JSON.stringify(source, null, 2));
      const file = `${outDir}/${className.replaceAll('.', '/')}.java`;
      fs.mkdirSync(file.slice(0, file.lastIndexOf('/')), { recursive: true });
      fs.writeFileSync(file, text);
      manifest.push({ class_name: className, file, bytes: Buffer.byteLength(text) });
      console.error(`dumped ${className}`);
    } catch (e) {
      manifest.push({ class_name: className, error: String(e) });
      console.error(`failed ${className}: ${String(e)}`);
    }
  }
  result = { count: classes.length, manifest };
}
else throw new Error(`Unknown operation ${op}`);
process.stdout.write(JSON.stringify(result, null, 2) + '\n');
child.kill();
