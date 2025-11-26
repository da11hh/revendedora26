-- ============================================================
-- SCRIPT COMPLETO PARA CONFIGURAR SUPABASE SEM AUTENTICAÇÃO
-- Execute este script no SQL Editor do Supabase
-- ============================================================

-- 1. Tornar user_id NULLABLE na tabela companies
ALTER TABLE companies 
  ALTER COLUMN user_id DROP NOT NULL;

-- 2. Desabilitar RLS na tabela companies (para testes/demo)
ALTER TABLE companies DISABLE ROW LEVEL SECURITY;

-- 3. Verificar se o bucket company-logos existe e criar se necessário
-- (Este comando não vai dar erro se o bucket já existir)
INSERT INTO storage.buckets (id, name, public)
VALUES ('company-logos', 'company-logos', true)
ON CONFLICT (id) DO NOTHING;

-- 4. Criar políticas de storage para permitir upload/leitura de logos
-- Remover políticas antigas se existirem
DROP POLICY IF EXISTS "Allow public to read logos" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to upload logos" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to update logos" ON storage.objects;
DROP POLICY IF EXISTS "Allow public to delete logos" ON storage.objects;

-- Criar novas políticas públicas
CREATE POLICY "Allow public to read logos"
ON storage.objects FOR SELECT
USING (bucket_id = 'company-logos');

CREATE POLICY "Allow public to upload logos"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'company-logos');

CREATE POLICY "Allow public to update logos"
ON storage.objects FOR UPDATE
USING (bucket_id = 'company-logos')
WITH CHECK (bucket_id = 'company-logos');

CREATE POLICY "Allow public to delete logos"
ON storage.objects FOR DELETE
USING (bucket_id = 'company-logos');

-- 5. Criar uma empresa de teste se não existir nenhuma
INSERT INTO companies (
  company_name,
  trading_name,
  primary_color,
  secondary_color,
  accent_color,
  plan_type,
  is_active
)
SELECT
  'Minha Empresa',
  'Empresa Demo',
  '#9b87f5',
  '#7e69ab',
  '#d946ef',
  'pro',
  true
WHERE NOT EXISTS (SELECT 1 FROM companies LIMIT 1);

-- 6. Verificar se tudo funcionou
SELECT 
  'Companies Table Check' as check_type,
  COUNT(*) as count,
  CASE WHEN COUNT(*) > 0 THEN '✓ OK' ELSE '✗ ERRO' END as status
FROM companies
UNION ALL
SELECT 
  'Storage Bucket Check' as check_type,
  COUNT(*) as count,
  CASE WHEN COUNT(*) > 0 THEN '✓ OK' ELSE '✗ ERRO' END as status
FROM storage.buckets WHERE id = 'company-logos';

-- 7. Mostrar a empresa criada/existente
SELECT 
  id,
  company_name,
  primary_color,
  secondary_color,
  accent_color,
  created_at
FROM companies
LIMIT 1;
