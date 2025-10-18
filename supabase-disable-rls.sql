-- TEMPORARY FIX: Disable RLS to test if that's the issue
-- This will allow inserts to work immediately
-- We'll re-enable with proper policies once it's working

-- Disable RLS on the waitlist table
ALTER TABLE waitlist DISABLE ROW LEVEL SECURITY;

-- Test this by submitting an email on your landing page
-- If it works, we know RLS was the issue and we can fix the policies properly
