-- Fix RLS Policies for Waitlist Table
-- Run this script in Supabase SQL Editor to fix the RLS issue

-- Step 1: Drop ALL existing policies on the waitlist table
DROP POLICY IF EXISTS "Allow public inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow anonymous inserts" ON waitlist;
DROP POLICY IF EXISTS "Allow authenticated reads" ON waitlist;
DROP POLICY IF EXISTS "Allow service role all" ON waitlist;
DROP POLICY IF EXISTS "Enable insert for anon users" ON waitlist;
DROP POLICY IF EXISTS "Enable read for authenticated users" ON waitlist;

-- Step 2: Ensure RLS is enabled
ALTER TABLE waitlist ENABLE ROW LEVEL SECURITY;

-- Step 3: Create INSERT policy for anonymous users
-- This allows anyone (including unauthenticated users) to insert emails
CREATE POLICY "Enable insert for anon users"
ON waitlist
FOR INSERT
TO anon, authenticated
WITH CHECK (true);

-- Step 4: Create SELECT policy for authenticated users only
-- This allows only authenticated users (you) to read the data
CREATE POLICY "Enable read for authenticated users"
ON waitlist
FOR SELECT
TO authenticated
USING (true);

-- Step 5: Verify the policies are active
SELECT
    schemaname,
    tablename,
    policyname,
    permissive,
    roles,
    cmd,
    qual,
    with_check
FROM pg_policies
WHERE tablename = 'waitlist';

-- Step 6: Test the setup
-- This should show that RLS is enabled and policies exist
SELECT
    tablename,
    rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public' AND tablename = 'waitlist';
