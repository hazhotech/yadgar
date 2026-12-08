# کۆمپانیای یادگار — سیستەمی کڕین و فرۆشتنی چیمەنتۆ

ستاک: HTML/JS (بێ build) · Supabase (Auth + داتا) · Cloudflare Pages · GitHub

```
public/            ← ماڵپەڕەکە (Cloudflare ئەمە بڵاو دەکاتەوە)
  index.html  sw.js  manifest.webmanifest  icons  _headers
build.sh           ← config.js لە env variables دروست دەکات
supabase.sql       ← خشتە و RLS (یەک جار)
config.example.js  ← نموونە بۆ تاقیکردنەوەی ناوخۆیی
```

## ١. Supabase
1. پرۆژەیەکی نوێ دروست بکە.
2. **Authentication → Users → Add user** — دوو بەکارهێنەر، "Auto Confirm User" چالاک بکە:
   - `admin@yadgar.app` — بەڕێوەبەر
   - `viewer@yadgar.app` — بینەر
3. **SQL Editor** — هەموو `supabase.sql` paste بکە و Run.
4. **Authentication → Sign In / Providers → Email**: "Allow new users to sign up" بکوژێنەوە.
5. **Project Settings → API**: `Project URL` و `anon / publishable key` کۆپی بکە.

لە چوونەژوورەوەدا تەنها `admin` یان `viewer` دەنووسرێت (`@yadgar.app` خۆکارانە زیاد دەکرێت).

## ٢. GitHub
ڕیپۆیەکی private دروست بکە و هەموو فایلەکان push بکە. `public/config.js` لە `.gitignore`دایە.

## ٣. Cloudflare Pages
**Workers & Pages → Create → Pages → Connect to Git** → ڕیپۆکە هەڵبژێرە:
- Framework preset: `None`
- Build command: `sh build.sh`
- Build output directory: `public`
- Environment variables:
  - `SUPABASE_URL` = Project URL
  - `SUPABASE_KEY` = anon / publishable key
  - `LOGIN_DOMAIN` = `yadgar.app` (ئارەزوومەندانە)

## ٤. گواستنەوەی داتای وەشانی ئۆفلاین
لە وەشانی کۆن: ڕێکخستن ← وەرگرتنی باکئەپ. لە وەشانی نوێ (بە admin): ڕێکخستن ← گەڕاندنەوەی باکئەپ.

## نوێکردنەوە
هەر جارێک گۆڕانکاری دەکەیت، لە `public/sw.js` ژمارەی `VERSION` زیاد بکە.

## ئاسایش
- بینەر لەسەر سێرڤەریش (RLS) هیچی پێ ناگۆڕدرێت — تەنها `yadgar_save()` دەتوانێت بنووسێت و تەنها بۆ admin.
- `yadgar_history`: هەر کاتژمێرێک کۆپییەک لە داتاکە، ٦٠ ڕۆژ دەمێنێتەوە (Table Editor).
