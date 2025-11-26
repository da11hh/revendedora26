import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

console.log('Checking companies table schema...\n');

// Try to get schema by attempting an insert with all fields
const testData = {
  company_name: 'Test Company',
  primary_color: '#9b87f5',
  secondary_color: '#7e69ab',
  accent_color: '#d946ef',
  color_palette: [],
  logo_url: null,
  branding_updated_at: new Date().toISOString()
};

const { data, error } = await supabase
  .from('companies')
  .insert(testData)
  .select();

if (error) {
  console.error('Error details:', error);
  console.log('\nMissing fields:', error.message);
} else {
  console.log('✓ All branding fields exist!');
  console.log('Test record created:', data);
  
  // Delete test record
  if (data && data[0]) {
    await supabase.from('companies').delete().eq('id', data[0].id);
    console.log('✓ Test record deleted');
  }
}
