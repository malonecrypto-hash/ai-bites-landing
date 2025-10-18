# Data Export & Management Guide

This guide shows you how to view, export, and manage your waitlist emails from Supabase.

## Viewing Your Waitlist Data

### Option 1: Table Editor (Visual Interface)

1. Go to https://supabase.com and log in
2. Select your project
3. Click **Table Editor** in left sidebar
4. Click **waitlist** table
5. You'll see all submissions with:
   - Email address
   - Source (which form: hero, pricing, footer)
   - User agent (browser info)
   - Referrer (where they came from)
   - Created timestamp
   - Updated timestamp

**Sorting & Filtering:**
- Click column headers to sort
- Use search box to find specific emails
- Filter by date range using the calendar icon

### Option 2: SQL Queries (Advanced)

Click **SQL Editor** in left sidebar and run queries:

```sql
-- View all signups
SELECT * FROM waitlist ORDER BY created_at DESC;

-- Count total signups
SELECT COUNT(*) as total FROM waitlist;

-- Signups by form source
SELECT
  source,
  COUNT(*) as count,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as percentage
FROM waitlist
GROUP BY source
ORDER BY count DESC;

-- Today's signups
SELECT * FROM waitlist
WHERE created_at >= CURRENT_DATE
ORDER BY created_at DESC;

-- This week's signups
SELECT * FROM waitlist
WHERE created_at >= CURRENT_DATE - INTERVAL '7 days'
ORDER BY created_at DESC;

-- Signups by day
SELECT
  DATE(created_at) as date,
  COUNT(*) as signups
FROM waitlist
GROUP BY DATE(created_at)
ORDER BY date DESC
LIMIT 30;

-- View analytics stats
SELECT * FROM waitlist_stats;

-- View daily breakdown
SELECT * FROM daily_signups LIMIT 30;
```

## Exporting Data

### Export to CSV (Easiest)

**From Table Editor:**
1. Go to **Table Editor** → **waitlist**
2. Click **Export** button (top right)
3. Choose **CSV** format
4. File downloads automatically
5. Open in Excel, Google Sheets, or any spreadsheet app

**From SQL Editor:**
1. Run a query (e.g., `SELECT * FROM waitlist ORDER BY created_at DESC`)
2. Click **Download CSV** button below results
3. Save file

### Export to JSON

**From Table Editor:**
1. Go to **Table Editor** → **waitlist**
2. Click **Export** button
3. Choose **JSON** format
4. File downloads automatically
5. Use for importing into other systems

### Export via API (Programmatic)

**Using curl:**
```bash
# Get your service_role key from Settings → API (keep this secret!)
curl 'https://YOUR_PROJECT_URL.supabase.co/rest/v1/waitlist?select=*' \
  -H "apikey: YOUR_SERVICE_ROLE_KEY" \
  -H "Authorization: Bearer YOUR_SERVICE_ROLE_KEY"
```

**Using Python:**
```python
import requests
import csv

# Replace with your credentials
PROJECT_URL = "https://YOUR_PROJECT_URL.supabase.co"
SERVICE_KEY = "YOUR_SERVICE_ROLE_KEY"  # From Settings → API

# Fetch data
response = requests.get(
    f"{PROJECT_URL}/rest/v1/waitlist",
    headers={
        "apikey": SERVICE_KEY,
        "Authorization": f"Bearer {SERVICE_KEY}"
    },
    params={"select": "*", "order": "created_at.desc"}
)

data = response.json()

# Export to CSV
with open('waitlist_export.csv', 'w', newline='') as f:
    if data:
        writer = csv.DictWriter(f, fieldnames=data[0].keys())
        writer.writeheader()
        writer.writerows(data)

print(f"Exported {len(data)} emails to waitlist_export.csv")
```

## Import to Email Marketing Platforms

### Mailchimp

1. Export waitlist to CSV (see above)
2. Log in to Mailchimp
3. Go to **Audience** → **Manage Audience** → **Import contacts**
4. Choose **CSV or tab-delimited text file**
5. Upload your exported file
6. Map columns: `email` → Email Address
7. Click **Import**

### ConvertKit

1. Export waitlist to CSV
2. Log in to ConvertKit
3. Go to **Subscribers** → **Import**
4. Choose **CSV file**
5. Upload your exported file
6. Map column: `email` → Email
7. Add tags (e.g., "AI Bites Waitlist", "Founding Member")
8. Click **Import**

### SendGrid

1. Export waitlist to CSV
2. Log in to SendGrid
3. Go to **Marketing** → **Contacts**
4. Click **Add Contacts** → **Upload CSV**
5. Upload your exported file
6. Map fields: `email` → email
7. Assign to a list (e.g., "AI Bites Waitlist")
8. Click **Upload**

### Custom Integration

If you have your own email system, use the Supabase API:

```javascript
// Example: Sync to your email service
const { data: waitlist } = await supabase
  .from('waitlist')
  .select('email, created_at')
  .order('created_at', { ascending: false });

// Process emails
for (const subscriber of waitlist) {
  await yourEmailService.addSubscriber({
    email: subscriber.email,
    signupDate: subscriber.created_at,
    tags: ['founding-member', 'ai-insights']
  });
}
```

## Automated Exports (Advanced)

### Daily Email Reports

Create a Supabase Edge Function to email you daily stats:

```sql
-- Create function to get daily report
CREATE OR REPLACE FUNCTION get_daily_report()
RETURNS json AS $$
  SELECT json_build_object(
    'total_signups', (SELECT COUNT(*) FROM waitlist),
    'today_signups', (SELECT COUNT(*) FROM waitlist WHERE created_at >= CURRENT_DATE),
    'week_signups', (SELECT COUNT(*) FROM waitlist WHERE created_at >= CURRENT_DATE - INTERVAL '7 days'),
    'signups_by_source', (
      SELECT json_object_agg(source, count)
      FROM (
        SELECT source, COUNT(*) as count
        FROM waitlist
        GROUP BY source
      ) sub
    )
  );
$$ LANGUAGE SQL;
```

### Webhook Notifications

Set up a webhook to get notified of new signups:

1. Go to **Database** → **Webhooks**
2. Click **Create a new webhook**
3. Configure:
   - **Table**: waitlist
   - **Events**: INSERT
   - **Webhook URL**: Your endpoint (e.g., Zapier webhook)
4. Use services like:
   - **Zapier**: Create Zap → Webhooks → Gmail/Slack
   - **n8n**: Webhook → Slack notification
   - **Make**: Webhook → Email notification

## Backup Your Data

### Manual Backup (Recommended Weekly)

1. Go to **Table Editor** → **waitlist**
2. Click **Export** → **CSV**
3. Save with date: `waitlist_backup_2025-10-15.csv`
4. Store in Google Drive / Dropbox

### Automated Backups

Supabase automatically backs up your database daily. To download:

1. Go to **Settings** → **Backups**
2. View available backups (7-day retention on free tier)
3. Click **Download** for any backup
4. Restore if needed

## Data Analysis

### Quick Stats Dashboard

Use the built-in analytics view:

```sql
SELECT * FROM waitlist_stats;
```

Returns:
- Total signups
- Days active
- Hero form signups
- Pricing form signups
- Footer form signups
- Today's signups
- This week's signups
- First signup date
- Latest signup date

### Conversion Tracking

See which form converts best:

```sql
SELECT
  source,
  COUNT(*) as signups,
  ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(), 2) as conversion_rate
FROM waitlist
GROUP BY source
ORDER BY signups DESC;
```

### Growth Trends

```sql
SELECT
  DATE(created_at) as date,
  COUNT(*) as daily_signups,
  SUM(COUNT(*)) OVER (ORDER BY DATE(created_at)) as cumulative_total
FROM waitlist
GROUP BY DATE(created_at)
ORDER BY date DESC
LIMIT 30;
```

## Data Privacy & GDPR

### Export User Data (GDPR Request)

If a user requests their data:

```sql
SELECT * FROM waitlist
WHERE email = 'user@example.com';
```

### Delete User Data (Right to be Forgotten)

```sql
DELETE FROM waitlist
WHERE email = 'user@example.com';
```

**Note:** Log in to Supabase dashboard to run DELETE queries (authenticated access required).

### Bulk Delete (Clean up test data)

```sql
-- Delete test emails
DELETE FROM waitlist
WHERE email LIKE '%test%'
   OR email LIKE '%example.com';

-- Delete old entries (optional)
DELETE FROM waitlist
WHERE created_at < NOW() - INTERVAL '1 year';
```

## Troubleshooting

**"Permission denied" when trying to export**
- Make sure you're logged into Supabase dashboard
- Check that you have the correct project selected

**CSV export is empty**
- Verify data exists: `SELECT COUNT(*) FROM waitlist;`
- Try refreshing the Table Editor page

**Can't see recent submissions**
- Wait 2-3 seconds for database to sync
- Refresh the Table Editor page
- Check browser console for errors

## Support

**Need help?**
- Supabase Docs: https://supabase.com/docs
- SQL Tutorial: https://supabase.com/docs/guides/database
- Community Discord: https://discord.supabase.com
- Email: malone.crypto.lee@gmail.com

---

**Pro Tip:** Set a weekly calendar reminder to export your data as backup. Even though Supabase is reliable, having your own backup gives peace of mind!
