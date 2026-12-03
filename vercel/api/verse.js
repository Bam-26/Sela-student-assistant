// Fetches one day's verse from the NLT API, so the key never reaches the app.
// Set NLT_API_KEY in the Vercel project's Environment Variables, never here.

// Only Sela's own list, so this URL can't spend the key on anything else.
// Keep in sync with lib/domain/engines/inspiration_verses.dart.
const ALLOWED = new Set([
  'Josh.1.9',
  'Ps.23.1',
  'Ps.27.1',
  'Ps.34.18',
  'Ps.46.1',
  'Ps.46.10',
  'Ps.55.22',
  'Ps.56.3',
  'Ps.73.26',
  'Ps.91.2',
  'Ps.118.24',
  'Ps.119.105',
  'Ps.121.1-2',
  'Ps.139.14',
  'Ps.143.8',
  'Prov.3.5-6',
  'Prov.16.3',
  'Prov.16.9',
  'Prov.18.10',
  'Eccl.3.1',
  'Isa.26.3',
  'Isa.40.29',
  'Isa.40.31',
  'Isa.41.10',
  'Isa.43.2',
  'Jer.29.11',
  'Lam.3.22-23',
  'Mic.6.8',
  'Nah.1.7',
  'Zeph.3.17',
  'Matt.5.14',
  'Matt.6.26',
  'Matt.6.33',
  'Matt.11.28',
  'Matt.19.26',
  'Mark.9.23',
  'Luke.1.37',
  'John.14.27',
  'John.16.33',
  'Rom.5.3-4',
  'Rom.8.28',
  'Rom.12.2',
  'Rom.12.12',
  'Rom.15.13',
  '1Cor.10.13',
  '1Cor.16.14',
  '2Cor.4.16',
  '2Cor.5.7',
  '2Cor.12.9',
  'Gal.6.9',
  'Eph.2.10',
  'Eph.4.32',
  'Phil.4.6',
  'Phil.4.13',
  'Col.3.23',
  '1Thess.5.16-18',
  '2Tim.1.7',
  'Heb.11.1',
  'Heb.13.8',
  'Jas.1.5',
  '1Pet.5.7',
  '1John.4.19',
]);

/// NLT passages come as HTML: footnotes, headings and verse numbers go.
function toPlainText(html) {
  return html
    .replace(/<span class="tn">[\s\S]*?<\/span>/g, ' ')
    .replace(/<a class="a-tn"[\s\S]*?<\/a>/g, ' ')
    .replace(/<h[1-6][^>]*>[\s\S]*?<\/h[1-6]>/g, ' ')
    .replace(/<span class="vn">[\s\S]*?<\/span>/g, ' ')
    .replace(/<[^>]+>/g, ' ')
    .replace(/&nbsp;/g, ' ')
    .replace(/&amp;/g, '&')
    .replace(/&#8217;|&rsquo;/g, '\u2019')
    .replace(/&#8216;|&lsquo;/g, '\u2018')
    .replace(/&#8220;|&ldquo;/g, '\u201C')
    .replace(/&#8221;|&rdquo;/g, '\u201D')
    .replace(/&#8212;|&mdash;/g, '\u2014')
    .replace(/\s+/g, ' ')
    .replace(/\s+([,.;:!?])/g, '$1')
    .trim();
}

export default async function handler(req, res) {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('Allow', 'GET');
  if (req.method !== 'GET') return res.status(405).json({ error: 'GET only' });
  if (Object.keys(req.query).some(name => name !== 'ref')) {
    return res.status(400).json({ error: 'unknown parameter' });
  }
  const ref = req.query.ref;
  const key = process.env.NLT_API_KEY;
  if (typeof ref !== 'string' || !ALLOWED.has(ref)) {
    return res.status(400).json({ error: 'unknown reference' });
  }
  if (!key) return res.status(500).json({ error: 'not configured' });
  try {
    const url =
      'https://api.nlt.to/api/passages?version=NLT' +
      `&ref=${encodeURIComponent(ref)}&key=${encodeURIComponent(key)}`;
    const upstream = await fetch(url, { signal: AbortSignal.timeout(8000), redirect: 'error' });
    if (!upstream.ok) return res.status(502).json({ error: 'upstream failed' });
    if (Number(upstream.headers.get('content-length')) > 256 * 1024) {
      await upstream.body?.cancel();
      return res.status(502).json({ error: 'upstream failed' });
    }
    const reader = upstream.body?.getReader();
    if (!reader) return res.status(502).json({ error: 'empty passage' });
    const chunks = [];
    let length = 0;
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      length += value.length;
      if (length > 256 * 1024) {
        await reader.cancel();
        return res.status(502).json({ error: 'upstream failed' });
      }
      chunks.push(value);
    }
    const text = toPlainText(Buffer.concat(chunks).toString('utf8'));
    if (!text) return res.status(502).json({ error: 'empty passage' });
    // A verse never changes: repeat requests stay off the API.
    res.setHeader('Cache-Control', 's-maxage=86400');
    return res.status(200).json({ reference: ref, text, translation: 'NLT' });
  } catch {
    return res.status(502).json({ error: 'upstream failed' });
  }
}
