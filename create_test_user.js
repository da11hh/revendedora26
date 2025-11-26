import { createClient } from '@supabase/supabase-js';

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const supabaseKey = process.env.VITE_SUPABASE_PUBLISHABLE_KEY;
const supabase = createClient(supabaseUrl, supabaseKey);

console.log('=== TESTE DE AUTENTICAÇÃO ===\n');

// Tentar criar usuário de teste
const testEmail = 'teste@upvendas.com';
const testPassword = 'teste123456';

console.log('1. Tentando criar usuário de teste...');
const { data: signUpData, error: signUpError } = await supabase.auth.signUp({
  email: testEmail,
  password: testPassword,
});

if (signUpError) {
  if (signUpError.message.includes('already registered')) {
    console.log('   ✓ Usuário já existe, fazendo login...');
    
    const { data: signInData, error: signInError } = await supabase.auth.signInWithPassword({
      email: testEmail,
      password: testPassword,
    });
    
    if (signInError) {
      console.error('   ✗ Erro ao fazer login:', signInError.message);
    } else {
      console.log('   ✓ Login realizado com sucesso!');
      console.log('   User ID:', signInData.user.id);
      console.log('   Email:', signInData.user.email);
    }
  } else {
    console.error('   ✗ Erro ao criar usuário:', signUpError.message);
  }
} else {
  console.log('   ✓ Usuário criado com sucesso!');
  console.log('   User ID:', signUpData.user.id);
  console.log('   Email:', signUpData.user.email);
}

console.log('\n=== CREDENCIAIS DE TESTE ===');
console.log('Email:', testEmail);
console.log('Senha:', testPassword);
console.log('\nUse estas credenciais para fazer login na aplicação.');
