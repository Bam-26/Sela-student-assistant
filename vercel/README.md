# Sela verse proxy

One Vercel function, `api/verse.js`. It fetches a verse from the NLT API so the
API key stays on the server and never reaches the app or this repository.

## Deploy

1. Import this repository in Vercel and set **Root Directory** to `vercel`.
2. In the project's **Environment Variables**, add `NLT_API_KEY` with your key.
3. Deploy, then check `https://<your-project>.vercel.app/api/verse?ref=John.14.27`.
   It should answer with JSON holding the verse text.
4. Build the app with the address:

   ```bash
   flutter run --dart-define=VERSE_PROXY_URL=https://<your-project>.vercel.app/api/verse
   ```

Without `VERSE_PROXY_URL`, the app can't get verses and shows a quote instead.

The function only answers for references in Sela's own list. If the list in
`lib/domain/engines/inspiration_verses.dart` changes, update `ALLOWED` too.

## Bundling the verses

After deploying, this writes all the NLT text into the app, so a verse can show on a first launch offline:

```bash
dart run tool/generate_nlt_verses.dart https://your-project.vercel.app/api/verse
```

Run it from the repo root and read the printed verses. If any verse fails, nothing is written.
