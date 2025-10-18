# RLS Troubleshooting Guide

## Problem
Getting error: "new row violates row-level security policy for table 'waitlist'"

## Root Cause
The RLS (Row Level Security) policies aren't properly configured to allow anonymous users to INSERT data.

## Solution Steps

### Step 1: Run the Fix Script
1. Go to your Supabase project dashboard
2. Click on **SQL Editor** in the left sidebar
3. Create a new query
4. Copy and paste the contents of `fix-rls-policies.sql`
5. Click **Run** to execute

### Step 2: Verify Policies Are Active
After running the script, you should see output showing:
- Policy name: "Enable insert for anon users"
- Roles: {anon, authenticated}
- Command: INSERT
- With check: true

### Step 3: Check Your Supabase Configuration
Make sure your `config.js` has the correct **anon key** (not service_role key):

```javascript
const SUPABASE_CONFIG = {
  url: 'https://YOUR_PROJECT.supabase.co',
  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...' // This should be the ANON key
};
```

**IMPORTANT:**
- Use `anon` key for client-side code (what you have in config.js)
- Do NOT use `service_role` key in client-side code (security risk)

### Step 4: Test the Insert
After running the fix script, try submitting an email on your landing page. It should work now!

## Common Issues

### Issue 1: Using the wrong API key
**Problem:** Using `service_role` key instead of `anon` key in config.js
**Solution:** Copy the "anon/public" key from Supabase Settings → API

### Issue 2: Policies not applied
**Problem:** Old policies conflicting with new ones
**Solution:** Run `fix-rls-policies.sql` which drops all old policies first

### Issue 3: RLS disabled
**Problem:** Someone ran `ALTER TABLE waitlist DISABLE ROW LEVEL SECURITY;`
**Solution:** The fix script re-enables RLS with `ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;`

## Verify Everything is Working

### Check 1: Verify RLS is Enabled
Run this in Supabase SQL Editor:
```sql
SELECT tablename, rowsecurity
FROM pg_tables
WHERE tablename = 'waitlist';
```
Should return: `rowsecurity = true`

### Check 2: Check Active Policies
Run this in Supabase SQL Editor:
```sql
SELECT policyname, roles, cmd
FROM pg_policies
WHERE tablename = 'waitlist';
```
Should show:
- "Enable insert for anon users" - {anon, authenticated} - INSERT
- "Enable read for authenticated users" - {authenticated} - SELECT

### Check 3: Test Anonymous Insert
Run this in Supabase SQL Editor:
```sql
-- This should work (simulates anonymous user)
SET ROLE anon;
INSERT INTO waitlist (email, source) VALUES ('test@example.com', 'test');
RESET ROLE;
```

If this works, your RLS policies are correct!

### Check 4: Test from Landing Page
1. Open your landing page
2. Enter an email address
3. Click "Subscribe Free"
4. Should see "You're Subscribed!" success modal

## Still Having Issues?

### Debug in Browser Console
1. Open your landing page
2. Press F12 to open Developer Tools
3. Go to Console tab
4. Try submitting an email
5. Look for error messages

Common error messages and fixes:

**"new row violates row-level security policy"**
- RLS policies aren't configured correctly
- Run `fix-rls-policies.sql` again

**"Invalid API key"**
- Check that `config.js` has the correct `anon` key
- Copy from Supabase Settings → API → "anon public" key

**"Failed to fetch"** or **CORS error**
- Check that your Supabase URL is correct
- Make sure you're not blocking the request with a firewall/adblocker

## Understanding RLS

### What is RLS?
Row Level Security (RLS) is a PostgreSQL security feature that controls which rows users can access.

### Why Use RLS?
- **Security:** Prevents unauthorized access to data
- **Privacy:** Users can only see data they're allowed to see
- **Compliance:** Helps meet data protection requirements

### How Our Setup Works

1. **Anonymous users (website visitors):**
   - Can INSERT emails (subscribe to newsletter)
   - Cannot SELECT/read any data
   - Cannot UPDATE or DELETE

2. **Authenticated users (you, the admin):**
   - Can SELECT/read all emails
   - Can INSERT emails
   - Cannot UPDATE or DELETE (add policies if needed)

3. **Service role (backend only):**
   - Full access to everything
   - Should NEVER be exposed to client-side code

## Best Practices

✅ **DO:**
- Use `anon` key in client-side code (landing page)
- Keep `service_role` key secret (only use in backend/server)
- Enable RLS on all tables
- Create specific policies for each use case

❌ **DON'T:**
- Disable RLS to "fix" errors
- Use `service_role` key in client-side code
- Use `WITH CHECK (true)` for SELECT policies (not needed)
- Give anonymous users more permissions than needed
