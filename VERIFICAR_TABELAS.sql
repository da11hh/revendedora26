-- ============================================================
-- SCRIPT DE VERIFICAÇÃO E DIAGNÓSTICO
-- Execute este script no SQL Editor do Supabase
-- ============================================================

-- 1. Verificar se a tabela commission_config existe
SELECT 
  table_name,
  table_type,
  CASE 
    WHEN table_name = 'commission_config' THEN '✓ TABELA EXISTE'
    ELSE '✗ TABELA NÃO ENCONTRADA'
  END as status
FROM information_schema.tables
WHERE table_schema = 'public' 
  AND table_name IN ('commission_config', 'companies');

-- 2. Verificar colunas da tabela commission_config
SELECT 
  column_name,
  data_type,
  is_nullable,
  column_default
FROM information_schema.columns
WHERE table_schema = 'public' 
  AND table_name = 'commission_config'
ORDER BY ordinal_position;

-- 3. Verificar se há dados na tabela
SELECT 
  'commission_config' as tabela,
  COUNT(*) as total_registros
FROM commission_config;

-- 4. Ver o registro default
SELECT * FROM commission_config WHERE id = 'default';

-- 5. Verificar políticas RLS
SELECT 
  schemaname,
  tablename,
  policyname,
  permissive,
  roles,
  cmd
FROM pg_policies
WHERE tablename = 'commission_config';

-- 6. Verificar se RLS está ativo
SELECT 
  tablename,
  rowsecurity as rls_enabled
FROM pg_tables
WHERE schemaname = 'public'
  AND tablename = 'commission_config';

-- ============================================================
-- SE A TABELA NÃO EXISTIR, EXECUTE ESTE COMANDO:
-- ============================================================

-- Criar tabela novamente (só execute se a verificação acima mostrar que não existe)
/*
CREATE TABLE IF NOT EXISTS public.commission_config (
  id TEXT PRIMARY KEY DEFAULT 'default',
  company_id UUID REFERENCES public.companies(id) ON DELETE CASCADE,
  use_dynamic_tiers BOOLEAN DEFAULT false,
  sales_tiers JSONB DEFAULT '[]'::jsonb,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Desabilitar RLS
ALTER TABLE public.commission_config DISABLE ROW LEVEL SECURITY;

-- Inserir dados padrão
INSERT INTO public.commission_config (id, use_dynamic_tiers, sales_tiers)
VALUES (
  'default',
  false,
  '[
    {"id": "1", "name": "Iniciante", "min_monthly_sales": 0, "max_monthly_sales": 2000, "reseller_percentage": 65, "company_percentage": 35},
    {"id": "2", "name": "Bronze", "min_monthly_sales": 2000, "max_monthly_sales": 4500, "reseller_percentage": 70, "company_percentage": 30},
    {"id": "3", "name": "Prata", "min_monthly_sales": 4500, "max_monthly_sales": 10000, "reseller_percentage": 75, "company_percentage": 25},
    {"id": "4", "name": "Ouro", "min_monthly_sales": 10000, "reseller_percentage": 80, "company_percentage": 20}
  ]'::jsonb
)
ON CONFLICT (id) DO NOTHING;
*/

-- ============================================================
-- DEPOIS DE EXECUTAR, FORCE O RELOAD DO SCHEMA CACHE:
-- ============================================================

-- Execute este comando para forçar o Supabase a atualizar o cache
NOTIFY pgrst, 'reload schema';
