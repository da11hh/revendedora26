import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

console.log('Criando bucket de storage para logos...\n');

// Criar bucket público para logos
const { data, error } = await supabase.storage.createBucket('company-logos', {
  public: true,
  fileSizeLimit: 5242880, // 5MB
  allowedMimeTypes: ['image/png', 'image/jpeg', 'image/jpg', 'image/svg+xml']
});

if (error) {
  if (error.message.includes('already exists')) {
    console.log('✓ Bucket company-logos já existe!');
  } else {
    console.error('✗ Erro ao criar bucket:', error);
  }
} else {
  console.log('✓ Bucket company-logos criado com sucesso!');
  console.log('  - Público: Sim');
  console.log('  - Tamanho máximo: 5MB');
  console.log('  - Formatos aceitos: PNG, JPG, SVG');
}

// Verificar bucket
const { data: buckets } = await supabase.storage.listBuckets();
const logosBucket = buckets.find(b => b.name === 'company-logos');

if (logosBucket) {
  console.log('\n✓ Bucket verificado com sucesso!');
  console.log('  Nome:', logosBucket.name);
  console.log('  ID:', logosBucket.id);
  console.log('  Público:', logosBucket.public);
}
