-- AI Insights Waitlist Database Schema
-- Copy and paste this entire file into Supabase SQL Editor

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

-- Add helpful comment
COMMENT ON TABLE waitlist IS 'Stores email signups from AI Insights landing page';
COMMENT ON COLUMN waitlist.email IS 'User email address (unique)';
COMMENT ON COLUMN waitlist.source IS 'Form location: hero, pricing, or footer';
COMMENT ON COLUMN waitlist.user_agent IS 'Browser user agent string for analytics';
COMMENT ON COLUMN waitlist.referrer IS 'Referrer URL (where user came from)';

-- Create indexes for faster queries
CREATE INDEX IF NOT EXISTS idx_waitlist_email ON waitlist(email);
CREATE INDEX IF NOT EXISTS idx_waitlist_created_at ON waitlist(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_waitlist_source ON waitlist(source);

-- Enable Row Level Security (RLS)
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- Policy: Allow anonymous inserts (for landing page submissions)
-- This allows anyone to submit emails without authentication
CREATE POLICY "Allow anonymous inserts" ON waitlist
  FOR INSERT
  TO anon
  WITH CHECK (true);

-- Policy: Only authenticated users can read (for you to view data)
-- This means only you (when logged into Supabase) can see the emails
CREATE POLICY "Allow authenticated reads" ON waitlist
  FOR SELECT
  TO authenticated
  USING (true);

-- Policy: Prevent updates and deletes from anonymous users
-- Only authenticated users (you) can modify data
CREATE POLICY "Prevent anonymous updates" ON waitlist
  FOR UPDATE
  TO anon
  USING (false);

CREATE POLICY "Prevent anonymous deletes" ON waitlist
  FOR DELETE
  TO anon
  USING (false);

-- Create function to auto-update the updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Create trigger to call the function on updates
CREATE TRIGGER update_waitlist_updated_at
  BEFORE UPDATE ON waitlist
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Create analytics view for quick stats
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

-- Grant access to the view
GRANT SELECT ON waitlist_stats TO authenticated;

-- Create daily signups view for trend analysis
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

-- Grant access to the view
GRANT SELECT ON daily_signups TO authenticated;

-- Optional: Create function to get signup count
CREATE OR REPLACE FUNCTION get_signup_count()
RETURNS INTEGER AS $$
  SELECT COUNT(*)::INTEGER FROM waitlist;
$$ LANGUAGE SQL SECURITY DEFINER;

-- Success message
DO $$
BEGIN
  RAISE NOTICE 'Schema created successfully! You can now:';
  RAISE NOTICE '1. Go to Table Editor to see the waitlist table';
  RAISE NOTICE '2. Run: SELECT * FROM waitlist_stats; for analytics';
  RAISE NOTICE '3. Configure your landing page with Supabase credentials';
END $$;
