# Admin panel setup

1. Create a project at https://supabase.com (region: Frankfurt).
2. Authentication -> Users -> Add user: the admin's email and password, with "Auto Confirm User".
3. Authentication -> Sign In / Providers: turn off "Allow new users to sign up".
4. SQL Editor: paste `supabase/setup.sql`, replace `YOUR_EMAIL`, and run it.
5. Put the Project URL and the anon / publishable key into `config.js`. Never use the secret key.
6. Commit and push.
7. Open `admin.html`, sign in, and click "Save changes" once to copy the current content into the database.

After step 7 the website reads from the database. The files in `content/` are only the fallback,
so edits made in Pages CMS no longer show. Remove `.pages.yml` once the panel works.

Try the panel without Supabase: run `python -m http.server`, then open
http://localhost:8000/admin.html?demo

Privacy policy: mention Supabase, and the anonymous visit and click counter.
