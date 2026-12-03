// Only public package names/versions are submitted; never code or user data.
import {readFile, writeFile} from 'node:fs/promises';
const inventory = JSON.parse(await readFile(new URL('../.dart_tool/security-audit/inventory.json', import.meta.url), 'utf8'));
const queries = inventory.hosted_packages.map(({name, version}) => ({package: {name, ecosystem:'Pub'}, version}));
const response = await fetch('https://api.osv.dev/v1/querybatch', {
  method:'POST', headers:{'Content-Type':'application/json'},
  body:JSON.stringify({queries}), signal:AbortSignal.timeout(20000), redirect:'error',
});
if (!response.ok) throw Error(`Advisory query failed: HTTP ${response.status}`);
const result = await response.json();
if (!Array.isArray(result.results) || result.results.length !== queries.length) throw Error('Incomplete advisory response');
const findings = result.results.flatMap((record,index) => (record.vulns ?? []).map(v => ({
  ...inventory.hosted_packages[index], id:v.id, modified:v.modified,
})));
const report = {date:new Date().toISOString().slice(0,10),source:'https://api.osv.dev/v1/querybatch',
  ecosystem:'Pub', packages:queries.length, findings,
  caveat:'Known advisories for locked hosted Dart packages only; excludes native transitive SDKs, undisclosed issues and binary/archive inspection.'};
await writeFile(new URL('../.dart_tool/security-audit/advisories.json',import.meta.url),JSON.stringify(report,null,2));
console.log(JSON.stringify(report,null,2));
