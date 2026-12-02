# Shared online game dashboard

This is a static web app with Supabase sign-in and shared cloud data. It starts with NOVA, EMPIREONE, ORBIT, PLAYZONE, GAMEBLAZE, and GAMEHUNT. Use **Add account** to grow the list. Each account can contain multiple games, and each game has a status and version.

## 1. Create the shared database

1. Create a Supabase project.
2. In **SQL Editor**, run all of `schema.sql`.
3. In **Authentication → Users**, invite your email and your partner’s email. Both users must accept their invitations.
4. In **SQL Editor**, run the final `insert into public.dashboard_members` statement shown at the bottom of `schema.sql`, replacing the sample addresses with both invited email addresses in lowercase.
5. In **Authentication → URL Configuration**, add the deployed app URL to the allowed redirect URLs. The app uses email sign-in links.

The app does not offer public sign-up. It only sends a sign-in link to an existing invited Supabase user. Database row policies allow access only to emails listed in `dashboard_members`.

## 2. Publish with GitHub Pages

1. On GitHub, create a repository named `game-dashboard`. For GitHub Free, make it **Public** to use Pages.
2. Open the new repository and choose **Add file → Upload files**.
3. Upload `index.html`, `schema.sql`, and `SETUP.md` from this folder. Keep `index.html` at the repository root.
4. Choose **Commit changes**.
5. Open **Settings → Pages**. Under **Build and deployment**, choose **Deploy from a branch**, select `main` and `/(root)`, then save.
6. Wait for GitHub Pages to finish publishing and copy the site URL shown under **Pages**. It will look like `https://YOUR-USERNAME.github.io/game-dashboard/`.

The site is a public static page. The game records remain in Supabase, where the sign-in and row security rules limit access to invited dashboard members. Do not upload database keys other than the publishable key, and never upload a secret or service-role key.

## 3. Connect each browser

1. Open the published site URL.
2. Paste the Supabase **Project URL** and **Publishable key** into the connection screen. Find these in the Supabase project’s API settings.
3. Use the same Project URL and Publishable key on your partner’s device.
4. Sign in with an invited email. The two accounts will see and edit the same cloud records.

The browser stores the project URL and publishable key locally. The publishable key is designed for browser use when Row Level Security is enabled. Never paste a Supabase secret or service-role key into the site; those keys bypass row security. GitHub Pages sites are public, even when hosted from a private repository on an eligible plan. See [GitHub Pages documentation](https://docs.github.com/en/pages/getting-started-with-github-pages/creating-a-github-pages-site).

## Sharing and access

The database is shared between the two email addresses listed in `dashboard_members`. Add another invited email to that table if you later want to share access with another person. The public app URL alone does not grant access.
