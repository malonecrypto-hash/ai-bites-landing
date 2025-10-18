-- DIAGNOSTIC SCRIPT - Run this to see what's wrong
-- Copy the output and we can troubleshoot from there

SELECT '=== 1. CHECK IF TABLE EXISTS ===' as step;
SELECT EXISTS (
    SELECT FROM pg_tables
    WHERE schemaname = 'public'
    AND tablename = 'waitlist'
) as table_exists;

SELECT '=== 2. CHECK RLS STATUS ===' as step;
SELECT
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
AND tablename = 'waitlist';

SELECT '=== 3. LIST ALL POLICIES ===' as step;
SELECT
    schemaname,
    tablename,
    policyname,
    permissive,
    roles::text as roles,
    cmd as command,
    qual::text as using_expression,
    with_check::text as with_check_expression
FROM pg_policies
WHERE tablename = 'waitlist'
ORDER BY cmd, policyname;

SELECT '=== 4. CHECK TABLE PERMISSIONS ===' as step;
SELECT
    grantee,
    string_agg(privilege_type, ', ') as privileges
FROM information_schema.table_privileges
WHERE table_schema = 'public'
AND table_name = 'waitlist'
GROUP BY grantee
ORDER BY grantee;

SELECT '=== 5. CHECK SCHEMA PERMISSIONS ===' as step;
SELECT
    nspname as schema_name,
    has_schema_privilege('anon', nspname, 'USAGE') as anon_has_usage,
    has_schema_privilege('authenticated', nspname, 'USAGE') as authenticated_has_usage
FROM pg_namespace
WHERE nspname = 'public';

SELECT '=== 6. TEST INSERT AS ANON ===' as step;
-- This will show if anon can insert
SET ROLE anon;
DO $$
DECLARE
    test_email TEXT := 'diagnose-' || extract(epoch from now())::int || '@test.com';
BEGIN
    BEGIN
        INSERT INTO waitlist (email, source) VALUES (test_email, 'diagnostic');
        RAISE NOTICE 'SUCCESS: Anon user CAN insert!';
        -- Clean up test data
        DELETE FROM waitlist WHERE email = test_email;
    EXCEPTION WHEN insufficient_privilege THEN
        RAISE NOTICE 'FAILED: insufficient_privilege - anon cannot insert';
    WHEN OTHERS THEN
        RAISE NOTICE 'FAILED: % - %', SQLSTATE, SQLERRM;
    END;
END$$;
RESET ROLE;

SELECT '=== 7. CHECK COLUMN DEFAULTS ===' as step;
SELECT
    column_name,
    data_type,
    column_default,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name = 'waitlist'
ORDER BY ordinal_position;

SELECT '=== DIAGNOSIS COMPLETE ===' as info;
SELECT 'Copy all the output above and send it for analysis' as next_step;
