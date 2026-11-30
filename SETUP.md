# Connecting the SMG Surgicals dashboard

1. supabase.com → sign in with smgsurgicals@gmail.com → New project
   - Name: smg-surgicals · Region: Mumbai (ap-south-1) · save the database password somewhere safe.
2. SQL Editor → New query → paste all of `supabase/schema.sql` → Run.
3. Authentication → Users → Add user → email smgsurgicals@gmail.com + a strong password (tick "Auto confirm").
4. Authentication → Sign In / Providers → turn OFF "Allow new users to sign up".
5. Authentication → URL Configuration → Site URL: https://www.smgsurgicals.com
6. Project Settings → API → copy "Project URL" and the "anon public" key into `config.js`.
   (Never use the service_role key on the website.)
7. Optional email alerts: web3forms.com → create access key for smgsurgicals@gmail.com → put it in `config.js` as web3formsKey.
8. Dashboard: https://www.smgsurgicals.com/admin/
