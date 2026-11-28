# LTT BD Simple — Elderly Companion (100% Free, Zero-Build, Instant Realtime)

Designed specifically for **elderly travellers**: large text, zero passwords, zero trip codes, instant auto-login, giant red **I NEED HELP (SOS)** button, live Street Map, Important Info, and fast Realtime chat.

## 3-Minute Setup (GitHub Pages + Supabase Free — $0/month)

1. **Run SQL in Supabase (30 seconds):**
   - Open your Supabase dashboard → **SQL Editor → + New query**.
   - Paste everything from **`supabase-setup.sql`** and click **Run**.

2. **Add Your Supabase Key in `config.js` (30 seconds):**
   - Open **`config.js`** in Notepad.
   - Confirm `SUPABASE_URL`, paste your **`anon` `public`** key into `SUPABASE_ANON_KEY`, and change `ADMIN_PIN` (default: `2026`) if you like. Save.

3. **Publish to GitHub Pages (1 minute — No Build Needed!):**
   - Push this `ltt-bd-simple` folder to a **public** GitHub repository using **GitHub Desktop**.
   - On GitHub, go to **Settings → Pages** → **Source: Deploy from a branch** → choose **`main`** / **`/ (root)`** → click **Save**.
   - Wait ~30 seconds and your site is live:
     - **Guest Link (share with elderly travellers):** `https://YOUR_USERNAME.github.io/YOUR_REPO/`
     - **Admin Panel:** `https://YOUR_USERNAME.github.io/YOUR_REPO/admin.html`
