-- AI Insights Waitlist Database Schema - FIXED VERSION
-- This version ensures RLS policies work correctly for anonymous inserts

-- Drop existing table and policies if they exist (for clean slate)
DROP TABLE IF EXISTS waitlist CASCADE;
DROP POLICY IF EXISTS "Allow anonymous inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow authenticated reads" ON waitlist;

-- Create waitlist table
CREATE TABLE waitlist (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  email TEXT NOT NULL UNIQUE,
  source TEXT,
  user_agent TEXT,
  referrer TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Add comments
COMMENT ON TABLE waitlist IS 'Stores email signups from AI Insights landing page';

-- Create indexes
CREATE INDEX idx_waitlist_email ON waitlist(email);
CREATE INDEX idx_waitlist_created_at ON waitlist(created_at DESC);
CREATE INDEX idx_waitlist_source ON waitlist(source);

-- Enable Row Level Security
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- CRITICAL: Allow anonymous users to INSERT
-- This policy must come BEFORE enabling RLS, or be permissive enough
CREATE POLICY "Allow public inserts"
ON waitlist
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Allow authenticated users (you) to read all data
CREATE POLICY "Allow authenticated reads"
ON waitlist
FOR SELECT
TO authenticated
USING (true);

-- Optional: Allow service_role full access (for admin operations)
CREATE POLICY "Allow service role all"
ON waitlist
FOR ALL
TO service_role
USING (true)
WITH CHECK (true);

-- Create function to auto-update timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger
CREATE TRIGGER update_waitlist_updated_at
  BEFORE UPDATE ON waitlist
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Create stats view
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

-- Create daily signups view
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

-- Grant view access
GRANT SELECT ON waitlist_stats TO authenticated;
GRANT SELECT ON daily_signups TO authenticated;

-- Verify RLS is enabled and policies exist
DO $$
BEGIN
  -- Check if RLS is enabled
  IF EXISTS (
    SELECT 1 FROM pg_tables
    WHERE schemaname = 'public'
    AND tablename = 'waitlist'
    AND rowsecurity = true
  ) THEN
    RAISE NOTICE '✅ RLS is enabled on waitlist table';
  ELSE
    RAISE WARNING '❌ RLS is NOT enabled on waitlist table';
  END IF;

  -- Check if policies exist
  IF EXISTS (
    SELECT 1 FROM pg_policies
    WHERE tablename = 'waitlist'
    AND policyname = 'Allow public inserts'
  ) THEN
    RAISE NOTICE '✅ Insert policy exists';
  ELSE
    RAISE WARNING '❌ Insert policy does NOT exist';
  END IF;

  RAISE NOTICE '🎉 Setup complete! Test by submitting an email on your landing page.';
END $$;
