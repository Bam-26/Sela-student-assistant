import test, { afterEach } from 'node:test';
import assert from 'node:assert/strict';
import handler from '../api/verse.js';

const originalFetch = globalThis.fetch;
const originalKey = process.env.NLT_API_KEY;
afterEach(() => {
  globalThis.fetch = originalFetch;
  if (originalKey === undefined) delete process.env.NLT_API_KEY;
  else process.env.NLT_API_KEY = originalKey;
});

function response() {
  return {code: 200, headers: {}, body: null,
    setHeader(key, value) { this.headers[key] = value; },
    status(code) { this.code = code; return this; },
    json(body) { this.body = body; return this; }};
}
test('rejects methods, arbitrary references and cache-busting parameters without fetch', async () => {
  globalThis.fetch = () => { throw Error('Unexpected network'); };
  for (const req of [
    {method:'POST', query:{ref:'Ps.23.1'}},
    {method:'GET', query:{ref:'arbitrary'}},
    {method:'GET', query:{ref:'Ps.23.1', random:'cache-bust'}},
    {method:'GET', query:{ref:['Ps.23.1','Ps.23.1']}},
  ]) {
    const res=response(); await handler(req,res);
    assert.equal(res.code, req.method==='POST'?405:400);
    assert.equal(res.headers['Cache-Control'],'no-store');
    assert.equal(res.headers['X-Content-Type-Options'],'nosniff');
  }
});
test('successful allowed response is sanitized and cached; upstream redirects are disabled', async () => {
  process.env.NLT_API_KEY='test-key';
  globalThis.fetch=async (url,options)=>{
    assert.equal(new URL(url).host,'api.nlt.to');
    assert.equal(options.redirect,'error');
    assert.ok(options.signal instanceof AbortSignal);
    return new Response('<h2>Title</h2><span class="vn">1</span>Sample &amp; text.', {status:200});
  };
  const res=response();await handler({method:'GET',query:{ref:'Ps.23.1'}},res);
  assert.equal(res.code,200);assert.equal(res.body.text,'Sample & text.');
  assert.equal(res.headers['Cache-Control'],'s-maxage=86400');
  assert.ok(!JSON.stringify(res.body).includes('test-key'));
});
test('untrusted upstream bodies are bounded and error details are not returned', async () => {
  process.env.NLT_API_KEY='test-key';
  globalThis.fetch=async ()=>new Response('x'.repeat(300*1024));
  const res=response();await handler({method:'GET',query:{ref:'Ps.23.1'}},res);
  assert.equal(res.code,502);assert.deepEqual(res.body,{error:'upstream failed'});
  assert.equal(res.headers['Cache-Control'],'no-store');
});
