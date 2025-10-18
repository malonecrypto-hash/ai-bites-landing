-- AI Insights Waitlist - Simple Setup (Run this entire script)

-- Step 1: Create the table
CREATE TABLE IF NOT EXISTS waitlist (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  source TEXT,
  user_agent TEXT,
  referrer TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Step 2: Create indexes for performance
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist(email);
CREATE INDEX IF NOT EXISTS idx_waitlist_created_at ON waitlist(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_waitlist_source ON waitlist(source);

-- Step 3: Enable Row Level Security
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- Step 4: Drop existing policies (if any) to start fresh
DROP POLICY IF EXISTS "Allow public inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow anonymous inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow authenticated reads" ON waitlist;
DROP POLICY IF EXISTS "Allow service role all" ON waitlist;

-- Step 5: Create INSERT policy for anonymous users (CRITICAL)
CREATE POLICY "Allow public inserts"
ON waitlist
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Step 6: Create SELECT policy for authenticated users (you only)
CREATE POLICY "Allow authenticated reads"
ON waitlist
FOR SELECT
TO authenticated
USING (true);

-- Step 7: Create update timestamp function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Step 8: Create trigger for auto-updating timestamps
DROP TRIGGER IF EXISTS update_waitlist_updated_at ON waitlist;
CREATE TRIGGER update_waitlist_updated_at
  BEFORE UPDATE ON waitlist
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Step 9: Create analytics views
CREATE OR REPLACE VIEW waitlist_stats AS
SELECT
  COUNT(*) as total_signups,
  COUNT(DISTINCT DATE(created_at)) as days_active,
  COUNT(CASE WHEN source = 'hero' THEN 1 END) as hero_signups,
  COUNT(CASE WHEN source = 'pricing' THEN 1 END) as pricing_signups,
  COUNT(CASE WHEN source = 'footer' THEN 1 END) as footer_signups,
  COUNT(CASE WHEN created_at >= CURRENT_DATE THEN 1 END) as today_signups,
  COUNT(CASE WHEN created_at >= CURRENT_DATE - INTERVAL '7 days' THEN 1 END) as week_signups,
  MIN(created_at) as first_signup,
  MAX(created_at) as latest_signup
FROM waitlist;

CREATE OR REPLACE VIEW daily_signups AS
SELECT
  DATE(created_at) as signup_date,
  COUNT(*) as signups,
  COUNT(CASE WHEN source = 'hero' THEN 1 END) as hero_count,
  COUNT(CASE WHEN source = 'pricing' THEN 1 END) as pricing_count,
  COUNT(CASE WHEN source = 'footer' THEN 1 END) as footer_count
FROM waitlist
GROUP BY DATE(created_at)
ORDER BY signup_date DESC;

-- Step 10: Grant permissions on views
GRANT SELECT ON waitlist_stats TO authenticated;
GRANT SELECT ON daily_signups TO authenticated;

-- Success! Test by submitting an email on your landing page.
