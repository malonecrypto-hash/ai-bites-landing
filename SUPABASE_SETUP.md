# Supabase Setup Guide for Email Collection

This guide will help you set up Supabase to collect and store waitlist emails from your landing page.

## Step 1: Create Supabase Account

1. Go to https://supabase.com
2. Click "Start your project"
3. Sign up with GitHub (recommended) or email
4. Create a new organization (use your name or company)

## Step 2: Create a New Project

1. Click "New Project"
2. Fill in:
   - **Name**: `ai-insights-waitlist` (or your preferred name)
   - **Database Password**: Generate a strong password (save this!)
   - **Region**: Choose closest to your users (e.g., US West, US East)
   - **Pricing Plan**: Free (perfect for starting)
3. Click "Create new project"
4. Wait 2-3 minutes for project initialization

## Step 3: Create the Waitlist Table

1. In your Supabase dashboard, click **SQL Editor** in the left sidebar
2. Click **New query**
3. Copy and paste this SQL (from `supabase-schema.sql`):

```sql
-- Create waitlist table
CREATE TABLE IF NOT EXISTS waitlist (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  source TEXT, -- which form: 'hero', 'pricing', 'footer'
  user_agent TEXT, -- browser info for analytics
  referrer TEXT, -- where they came from
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for faster email lookups
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist(email);
CREATE INDEX IF NOT EXISTS idx_waitlist_created_at ON waitlist(created_at DESC);

-- Enable Row Level Security
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- Create policy: Allow anonymous inserts (for landing page submissions)
CREATE POLICY "Allow anonymous inserts" ON waitlist
  FOR INSERT
  TO anon
  WITH CHECK (true);

-- Create policy: Only authenticated users can read (for you to view data)
CREATE POLICY "Allow authenticated reads" ON waitlist
  FOR SELECT
  TO authenticated
  USING (true);

-- Create updated_at trigger
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER update_waitlist_updated_at
  BEFORE UPDATE ON waitlist
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Create view for analytics (optional)
CREATE OR REPLACE VIEW waitlist_stats AS
SELECT
  COUNT(*) as total_signups,
  COUNT(DISTINCT DATE(created_at)) as days_active,
  COUNT(CASE WHEN source = 'hero' THEN 1 END) as hero_signups,
  COUNT(CASE WHEN source = 'pricing' THEN 1 END) as pricing_signups,
  COUNT(CASE WHEN source = 'footer' THEN 1 END) as footer_signups,
  MIN(created_at) as first_signup,
  MAX(created_at) as latest_signup
FROM waitlist;
```

4. Click **Run** (or press Cmd/Ctrl + Enter)
5. You should see "Success. No rows returned" - this means the table was created!

## Step 4: Get Your API Credentials

1. Click **Settings** (gear icon in left sidebar)
2. Click **API** under Project Settings
3. Copy these two values (you'll need them):

   **Project URL**: `https://xxxxxxxxxxxxx.supabase.co`
   **anon public key**: `eyJhbGc...` (long token starting with eyJ)

## Step 5: Configure Your Landing Page

1. Open `/landingPage/config.js` (already created for you)
2. Replace the placeholder values:

```javascript
const SUPABASE_CONFIG = {
  url: 'https://YOUR_PROJECT_URL.supabase.co', // from Step 4
  anonKey: 'YOUR_ANON_KEY_HERE' // from Step 4
};
```

3. Save the file

## Step 6: Update index.html

1. Open `/landingPage/index.html`
2. Find the line `<script src="js/app.js"></script>` (near the bottom)
3. Add these lines BEFORE it:

```html
<!-- Supabase Client -->
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2"></script>
<script src="config.js"></script>
<script src="js/app.js"></script>
```

## Step 7: Test the Integration

1. Make sure your local server is running: `python3 -m http.server 8001`
2. Open http://localhost:8001 in your browser
3. Submit an email through any form
4. Go back to Supabase dashboard
5. Click **Table Editor** in left sidebar
6. Click **waitlist** table
7. You should see your submitted email!

## Step 8: View Your Data

### Option A: Supabase Dashboard (Easy)
1. Go to **Table Editor** → **waitlist**
2. See all submissions with timestamps
3. Click **Export to CSV** button to download

### Option B: SQL Query (Advanced)
1. Go to **SQL Editor**
2. Run queries like:

```sql
-- See all emails
SELECT * FROM waitlist ORDER BY created_at DESC;

-- Count by source
SELECT source, COUNT(*) as count
FROM waitlist
GROUP BY source;

-- Today's signups
SELECT * FROM waitlist
WHERE created_at >= CURRENT_DATE;

-- View stats
SELECT * FROM waitlist_stats;
```

## Troubleshooting

### "Failed to submit email" error
- Check browser console (F12) for detailed error
- Verify your Project URL and anon key in `config.js`
- Make sure you ran the SQL schema completely

### Emails not appearing in dashboard
- Wait 2-3 seconds and refresh the Table Editor
- Check SQL Editor for any policy errors
- Verify RLS policies are enabled

### CORS errors
- Supabase automatically allows all origins for anon key
- If issues persist, go to **Authentication** → **URL Configuration** → add `http://localhost:8001`

## Security Notes

**Is the anon key safe to expose?**
✅ YES - The anon key is designed to be public. Row Level Security (RLS) policies protect your data:
- Anonymous users can only INSERT (submit emails)
- Only YOU (authenticated) can SELECT (read emails)
- Nobody can UPDATE or DELETE without authentication

**Protecting against spam:**
- The `UNIQUE` constraint on email prevents duplicate submissions
- Consider adding rate limiting in production (Supabase has built-in rate limits)
- Add Cloudflare or similar CDN for DDoS protection

## Next Steps

### Enable Email Notifications (Optional)
Get notified when someone signs up:

1. Go to **Database** → **Webhooks**
2. Click **Create a new webhook**
3. Configure:
   - **Table**: waitlist
   - **Events**: INSERT
   - **Webhook URL**: Use services like:
     - Zapier webhook → Email
     - n8n webhook → Slack notification
     - Your own API endpoint

### Export for Email Marketing
When ready to send emails:

1. Go to **Table Editor** → **waitlist**
2. Click **Export** button
3. Choose CSV format
4. Import into Mailchimp/ConvertKit/SendGrid

### Add More Fields (Optional)
Want to collect more data? Add columns:

```sql
ALTER TABLE waitlist
ADD COLUMN company TEXT,
ADD COLUMN role TEXT,
ADD COLUMN heard_from TEXT;
```

Then update the landing page forms to collect these fields.

## Costs

**Free Tier Includes:**
- 500 MB database space (thousands of emails)
- 50,000 monthly active users
- 2 GB file storage
- Unlimited API requests
- Social Auth

**You won't pay anything** unless you exceed these limits (unlikely for a waitlist).

## Support

**Questions?**
- Supabase Docs: https://supabase.com/docs
- Discord Community: https://discord.supabase.com
- Email me: malone.crypto.lee@gmail.com

---

**Setup Time:** ~15 minutes
**Technical Difficulty:** Beginner-friendly (copy/paste SQL)
**Cost:** Free forever (for typical waitlist usage)
