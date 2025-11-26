import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;

console.log('Testing Supabase connection...');
console.log('URL:', supabaseUrl ? '✓ Set' : '✗ Missing');
console.log('Key:', supabaseKey ? '✓ Set' : '✗ Missing');

const supabase = createClient(supabaseUrl, supabaseKey);

// Test connection
const { data, error } = await supabase
  .from('companies')
  .select('*')
  .limit(1);

if (error) {
  console.error('Error:', error);
} else {
  console.log('✓ Connection successful!');
  console.log('Data:', data);
}
