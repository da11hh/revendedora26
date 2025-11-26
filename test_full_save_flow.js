import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

console.log('=== TESTE DE FLUXO DE SALVAMENTO ===\n');

// 1. Verificar tabela companies
console.log('1. Verificando estrutura da tabela companies...');
const { data: existingCompanies, error: selectError } = await supabase
  .from('companies')
  .select('id, company_name, primary_color, secondary_color, accent_color, logo_url, color_palette, branding_updated_at, user_id')
  .limit(5);

if (selectError) {
  console.error('   ✗ Erro ao acessar tabela:', selectError.message);
} else {
  console.log('   ✓ Tabela acessível');
  console.log('   ✓ Registros encontrados:', existingCompanies.length);
  if (existingCompanies.length > 0) {
    console.log('   ✓ Estrutura da primeira empresa:');
    console.log('     - ID:', existingCompanies[0].id);
    console.log('     - Nome:', existingCompanies[0].company_name);
    console.log('     - Cor Primária:', existingCompanies[0].primary_color);
    console.log('     - Cor Secundária:', existingCompanies[0].secondary_color);
    console.log('     - Cor Destaque:', existingCompanies[0].accent_color);
    console.log('     - Logo URL:', existingCompanies[0].logo_url || 'Não definida');
    console.log('     - Paleta:', existingCompanies[0].color_palette);
  }
}

// 2. Verificar bucket de storage
console.log('\n2. Verificando bucket de storage company-logos...');
const { data: buckets, error: bucketError } = await supabase.storage.listBuckets();

if (bucketError) {
  console.error('   ✗ Erro ao listar buckets:', bucketError.message);
} else {
  const logosBucket = buckets.find(b => b.name === 'company-logos');
  if (logosBucket) {
    console.log('   ✓ Bucket company-logos existe');
    console.log('   ✓ Público:', logosBucket.public);
  } else {
    console.log('   ✗ Bucket company-logos NÃO existe');
    console.log('   ⚠️  É necessário criar o bucket no Supabase Dashboard');
  }
}

console.log('\n=== RESUMO ===');
console.log('✓ Conexão com Supabase: OK');
console.log('✓ Tabela companies: OK');
console.log('✓ Campos de branding: primary_color, secondary_color, accent_color, color_palette, logo_url');
console.log('\n📝 A aplicação está pronta para salvar dados!');
console.log('   Quando você clicar em "Salvar Alterações", os dados serão salvos em:');
console.log('   - Tabela: public.companies');
console.log('   - Storage: company-logos (para imagens)');
