import { createClient } from '@supabase/supabase-js';

const supabaseUrl = import.meta.env.VITE_SUPABASE_URL?.trim();
const supabaseAnonKey = import.meta.env.VITE_SUPABASE_ANON_KEY?.trim();

if (!supabaseUrl || !supabaseAnonKey) {
  const missingVariables = [
    !supabaseUrl && 'VITE_SUPABASE_URL',
    !supabaseAnonKey && 'VITE_SUPABASE_ANON_KEY',
  ].filter(Boolean);
  throw new Error(
    `Missing Supabase configuration: ${missingVariables.join(', ')}. ` +
    'Set these values in your local .env file.'
  );
}

export const supabase = createClient(supabaseUrl, supabaseAnonKey);
