-- Comprehensive RLS Fix for Waitlist Table
-- This script fixes the "new row violates row-level security policy" error

-- STEP 1: Check current state
SELECT 'Current RLS status:' as step;
SELECT tablename, rowsecurity
FROM pg_tables
WHERE tablename = 'waitlist' AND schemaname = 'public';

SELECT 'Current policies:' as step;
SELECT policyname, roles, cmd
FROM pg_policies
WHERE tablename = 'waitlist';

-- STEP 2: Drop ALL existing policies (including any hidden ones)
DO $$
DECLARE
    pol RECORD;
BEGIN
    FOR pol IN
        SELECT policyname
        FROM pg_policies
        WHERE schemaname = 'public'
        AND tablename = 'waitlist'
    LOOP
        EXECUTE format('DROP POLICY IF EXISTS %I ON waitlist', pol.policyname);
    END LOOP;
END $$;

-- STEP 3: Temporarily disable RLS to clear any issues
ALTER TABLE waitlist DISABLE ROW LEVEL SECURITY;

-- STEP 4: Re-enable RLS
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- STEP 5: Create a single, permissive INSERT policy for ALL roles
-- This is the most permissive policy - if this doesn't work, the issue is elsewhere
CREATE POLICY "Allow all inserts"
ON waitlist
FOR INSERT
TO public  -- 'public' means everyone, including anon
WITH CHECK (true);

-- STEP 6: Create SELECT policy for authenticated users
CREATE POLICY "Allow authenticated reads"
ON waitlist
FOR SELECT
TO authenticated
USING (true);

-- STEP 7: Grant explicit table permissions
GRANT INSERT ON waitlist TO anon;
GRANT INSERT ON waitlist TO authenticated;
GRANT SELECT ON waitlist TO authenticated;

-- STEP 8: Verify everything is set up correctly
SELECT 'Verification - RLS should be ON:' as step;
SELECT tablename, rowsecurity as rls_enabled
FROM pg_tables
WHERE tablename = 'waitlist' AND schemaname = 'public';

SELECT 'Verification - Should show 2 policies:' as step;
SELECT
    policyname,
    cmd as operation,
    roles,
    permissive,
    with_check
FROM pg_policies
WHERE tablename = 'waitlist'
ORDER BY cmd;

SELECT 'Verification - Table permissions:' as step;
SELECT
    grantee,
    privilege_type
FROM information_schema.role_table_grants
WHERE table_name = 'waitlist'
AND table_schema = 'public';

-- STEP 9: Test insert as anonymous user
SELECT 'Test - Attempting insert as anon user:' as step;
SET ROLE anon;
INSERT INTO waitlist (email, source, user_agent)
VALUES ('test-' || floor(random() * 10000)::text || '@test.com', 'sql-test', 'SQL Test');
RESET ROLE;

SELECT 'SUCCESS - If you see this, RLS is working correctly!' as result;
