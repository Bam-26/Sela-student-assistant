# Future improvements

Ideas for later, not for now.

## Language
- Bring back a language setting with a full Bahasa Indonesia UI. The `id` strings, `AppSettings.locale` and `SelaApp.locale` are still there. To restore it: finish the `id` text, add the choice back to Settings, and use `settings.locale` again in `lib/app.dart` and `notificationLanguage`.

## Security
- Add real rate limiting to `vercel/api/verse.js` if traffic grows.
