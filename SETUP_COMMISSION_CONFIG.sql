-- ============================================================
-- CONFIGURAÇÃO DA TABELA DE COMISSÕES SEM AUTENTICAÇÃO
-- Execute este script no SQL Editor do Supabase
-- ============================================================

-- 1. Adicionar campos de branding na tabela companies (se não existirem)
ALTER TABLE public.companies
ADD COLUMN IF NOT EXISTS accent_color TEXT DEFAULT '#d946ef',
ADD COLUMN IF NOT EXISTS color_palette JSONB DEFAULT '[]'::jsonb,
ADD COLUMN IF NOT EXISTS branding_updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- 2. Criar tabela de configuração de comissões
CREATE TABLE IF NOT EXISTS public.commission_config (
  id TEXT PRIMARY KEY DEFAULT 'default',
  company_id UUID REFERENCES public.companies(id) ON DELETE CASCADE,
  use_dynamic_tiers BOOLEAN DEFAULT false,
  sales_tiers JSONB DEFAULT '[]'::jsonb,
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 3. Desabilitar RLS na tabela commission_config (para funcionar sem autenticação)
ALTER TABLE public.commission_config DISABLE ROW LEVEL SECURITY;

-- 4. Inserir configuração padrão de comissões
INSERT INTO public.commission_config (id, use_dynamic_tiers, sales_tiers)
VALUES (
  'default',
  false,
  '[
    {
      "id": "1",
      "name": "Iniciante",
      "min_monthly_sales": 0,
      "max_monthly_sales": 2000,
      "reseller_percentage": 65,
      "company_percentage": 35
    },
    {
      "id": "2",
      "name": "Bronze",
      "min_monthly_sales": 2000,
      "max_monthly_sales": 4500,
      "reseller_percentage": 70,
      "company_percentage": 30
    },
    {
      "id": "3",
      "name": "Prata",
      "min_monthly_sales": 4500,
      "max_monthly_sales": 10000,
      "reseller_percentage": 75,
      "company_percentage": 25
    },
    {
      "id": "4",
      "name": "Ouro",
      "min_monthly_sales": 10000,
      "reseller_percentage": 80,
      "company_percentage": 20
    }
  ]'::jsonb
)
ON CONFLICT (id) DO UPDATE SET
  sales_tiers = EXCLUDED.sales_tiers,
  updated_at = NOW();

-- 5. Verificar se tudo funcionou
SELECT 
  'Commission Config Check' as check_type,
  COUNT(*) as count,
  CASE WHEN COUNT(*) > 0 THEN '✓ OK' ELSE '✗ ERRO' END as status
FROM commission_config
UNION ALL
SELECT 
  'Companies Branding Check' as check_type,
  COUNT(*) as count,
  CASE WHEN COUNT(*) > 0 THEN '✓ OK' ELSE '✗ ERRO' END as status
FROM companies WHERE accent_color IS NOT NULL;

-- 6. Mostrar a configuração criada
SELECT 
  id,
  use_dynamic_tiers,
  jsonb_array_length(sales_tiers) as num_tiers,
  created_at,
  updated_at
FROM commission_config
WHERE id = 'default';

-- 7. Mostrar as faixas de comissão configuradas
SELECT 
  jsonb_array_elements(sales_tiers)->>'name' as tier_name,
  (jsonb_array_elements(sales_tiers)->>'min_monthly_sales')::numeric as min_sales,
  (jsonb_array_elements(sales_tiers)->>'max_monthly_sales')::numeric as max_sales,
  (jsonb_array_elements(sales_tiers)->>'reseller_percentage')::numeric as reseller_pct,
  (jsonb_array_elements(sales_tiers)->>'company_percentage')::numeric as company_pct
FROM commission_config
WHERE id = 'default';
