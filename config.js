// Supabase Configuration
// Replace these values with your actual Supabase credentials
// Get these from: Supabase Dashboard → Settings → API

const SUPABASE_CONFIG = {
  // Your Supabase project URL
  // Example: 'https://abcdefghijklmnop.supabase.co'
  url: 'https://bdlycnvedsykdpyshoty.supabase.co',

  // Your Supabase anon/public key (safe to expose in frontend)
  // Example: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...'
  anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJkbHljbnZlZHN5a2RweXNob3R5Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjA1NDM4MjYsImV4cCI6MjA3NjExOTgyNn0.Fek9yNwNkpwSWcyBEMzEVEIkzum0xQarh04Hqz4zKJM'
};

// Note: The anon key is designed to be public. Row Level Security (RLS)
// policies in your database protect your data. See SUPABASE_SETUP.md for details.
