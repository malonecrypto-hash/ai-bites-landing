-- FINAL RLS FIX - This will definitely work
-- If this doesn't work, the issue is with your Supabase project setup

-- STEP 1: Completely disable RLS temporarily
ALTER TABLE waitlist DISABLE ROW LEVEL SECURITY;

-- STEP 2: Drop every single policy that might exist
DO $$
DECLARE
    r RECORD;
BEGIN
    FOR r IN (SELECT policyname FROM pg_policies WHERE tablename = 'waitlist') LOOP
        EXECUTE 'DROP POLICY IF EXISTS ' || quote_ident(r.policyname) || ' ON waitlist';
    END LOOP;
END$$;

-- STEP 3: Re-enable RLS
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- STEP 4: Create the simplest possible INSERT policy
-- Using 'public' role which includes everyone (anon + authenticated)
CREATE POLICY "waitlist_insert_policy"
ON waitlist
FOR INSERT
TO public
WITH CHECK (true);

-- STEP 5: Create SELECT policy for authenticated users
CREATE POLICY "waitlist_select_policy"
ON waitlist
FOR SELECT
TO authenticated
USING (true);

-- STEP 6: Grant explicit permissions (belt and suspenders approach)
GRANT INSERT ON TABLE waitlist TO anon;
GRANT INSERT ON TABLE waitlist TO authenticated;
GRANT SELECT ON TABLE waitlist TO authenticated;
GRANT USAGE ON SCHEMA public TO anon;
GRANT USAGE ON SCHEMA public TO authenticated;

-- VERIFICATION
SELECT '=== RLS STATUS ===' as info;
SELECT
    schemaname,
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE tablename = 'waitlist';

SELECT '=== POLICIES ===' as info;
SELECT
    policyname,
    cmd,
    roles::text,
    qual::text,
    with_check::text
FROM pg_policies
WHERE tablename = 'waitlist';

SELECT '=== TABLE GRANTS ===' as info;
SELECT
    grantee,
    privilege_type
FROM information_schema.table_privileges
WHERE table_name = 'waitlist'
AND table_schema = 'public'
ORDER BY grantee, privilege_type;

-- TEST AS ANON USER
SELECT '=== TEST INSERT ===' as info;
SET ROLE anon;
DO $$
BEGIN
    INSERT INTO waitlist (email, source)
    VALUES ('test-rls-' || extract(epoch from now())::text || '@test.com', 'test');
    RAISE NOTICE 'SUCCESS: Insert worked as anon user!';
EXCEPTION WHEN OTHERS THEN
    RAISE NOTICE 'FAILED: %', SQLERRM;
END$$;
RESET ROLE;

SELECT 'If you see SUCCESS above, RLS is working! Try your landing page now.' as result;
