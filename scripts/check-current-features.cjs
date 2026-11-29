// Run from any directory: node scripts/check-current-features.cjs [lua-executable]
// Set FENGARI_LUA to lua-cli.js to use an existing Fengari installation instead.
const fs=require('fs'),path=require('path'),cp=require('child_process'),os=require('os');
const root=path.resolve(__dirname,'..');
const toc=fs.readFileSync(path.join(root,'Uber/Uber.toc'),'utf8');
if(toc!==fs.readFileSync(path.join(root,'Uber/Uber_Camelot.toc'),'utf8'))throw Error('Client TOCs differ');
const files=toc.split(/\r?\n/).map(s=>s.trim()).filter(s=>s&&!s.startsWith('#'));
for(const f of files)if(!/^[A-Za-z][A-Za-z0-9_]*\.lua$/.test(f)||!fs.existsSync(path.join(root,'Uber',f)))throw Error('Invalid manifest entry: '+f);
if(files.at(-1)!=='Protocol.lua')throw Error('Protocol must load last');
const dir=fs.mkdtempSync(path.join(os.tmpdir(),'uber-current-checks-'));
const runner=process.env.FENGARI_LUA?process.execPath:(process.argv[2]||'lua');
const args=process.env.FENGARI_LUA?[process.env.FENGARI_LUA]:[];
try{
 for(const test of ['uber-open-providers','uber-summon-log']){
  const file=path.join(dir,test+'.lua');
  const list=files.map(f=>JSON.stringify(f.slice(0,-4))).join(',');
  fs.writeFileSync(file,`UBER_RUNTIME_FILES={${list}}\nassert(loadfile('tests/${test}.lua'))()\n`);
  const r=cp.spawnSync(runner,[...args,file],{cwd:root,encoding:'utf8',timeout:120000,maxBuffer:2e6});
  const output=(r.stdout||'')+(r.stderr||'');
  if(r.error||r.status!==0||r.stderr||!/^PASS[: ]/m.test(r.stdout||''))throw Error(test+': '+(r.error||output));
  process.stdout.write(output);
 }
}finally{
 // Only remove the files created here; no recursive cleanup of computed paths.
 for(const name of fs.readdirSync(dir))fs.unlinkSync(path.join(dir,name));
 fs.rmdirSync(dir);
}
