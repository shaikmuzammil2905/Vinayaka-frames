import { createClient } from '@supabase/supabase-js';

const DEFAULT_SUPABASE_URL = 'https://dfjsuqnfyaujecrygmgl.supabase.co';
const DEFAULT_SUPABASE_ANON_KEY = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRmanN1cW5meWF1amVjcnlnbWdsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTgwMTAyMTcsImV4cCI6MjExMzU4NjIxN30.kFGr_8e0Z-murHSmjUBLftWnwCRtdCOO6XPvIix3uJo';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL || DEFAULT_SUPABASE_URL;
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY || DEFAULT_SUPABASE_ANON_KEY;

export const isSupabaseConfigured = Boolean(
  supabaseUrl && supabaseAnonKey && /^https?:\/\//i.test(supabaseUrl)
);

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
