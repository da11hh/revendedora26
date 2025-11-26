-- =====================================================
-- SCRIPT COMPLETO PARA CRIAR A TABELA COMPANIES
-- Execute este script no Supabase SQL Editor
-- =====================================================

-- 1. Criar tipos ENUM necessários
CREATE TYPE IF NOT EXISTS public.plan_type AS ENUM ('basic', 'pro', 'enterprise');

-- 2. Criar função para atualizar updated_at automaticamente
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- 3. Criar a tabela companies com todos os campos
CREATE TABLE IF NOT EXISTS public.companies (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    user_id UUID NOT NULL REFERENCES auth.users(id),
    company_name TEXT NOT NULL,
    trading_name TEXT,
    cnpj TEXT UNIQUE,
    
    -- Campos de Branding/Personalização
    logo_url TEXT,
    primary_color TEXT DEFAULT '#000000',
    secondary_color TEXT DEFAULT '#ffffff',
    accent_color TEXT DEFAULT '#d946ef',
    color_palette JSONB DEFAULT '[]'::jsonb,
    branding_updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    
    -- Outros campos
    subdomain TEXT UNIQUE,
    plan_type public.plan_type DEFAULT 'basic',
    payment_gateway TEXT,
    gateway_credentials JSONB,
    commission_settings JSONB DEFAULT '{"levels": [], "company_retention": 0, "calculation_method": "cascade", "holding_period_days": 30}'::jsonb,
    minimum_withdrawal NUMERIC(10,2) DEFAULT 50.00,
    withdrawal_fee_percentage NUMERIC(5,2) DEFAULT 0,
    withdrawal_fee_fixed NUMERIC(10,2) DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- 4. Criar trigger para atualizar updated_at automaticamente
DROP TRIGGER IF EXISTS update_companies_updated_at ON public.companies;
CREATE TRIGGER update_companies_updated_at
    BEFORE UPDATE ON public.companies
    FOR EACH ROW
    EXECUTE FUNCTION public.update_updated_at_column();

-- 5. Criar índices para performance
CREATE INDEX IF NOT EXISTS idx_companies_user_id ON public.companies(user_id);
CREATE INDEX IF NOT EXISTS idx_companies_subdomain ON public.companies(subdomain);
CREATE INDEX IF NOT EXISTS idx_companies_branding_updated ON public.companies(branding_updated_at);

-- 6. Adicionar comentários para documentação
COMMENT ON TABLE public.companies IS 'Tabela de empresas/marcas da plataforma';
COMMENT ON COLUMN public.companies.logo_url IS 'URL pública da logo armazenada no Supabase Storage';
COMMENT ON COLUMN public.companies.primary_color IS 'Cor primária em formato hexadecimal (#RRGGBB)';
COMMENT ON COLUMN public.companies.secondary_color IS 'Cor secundária em formato hexadecimal';
COMMENT ON COLUMN public.companies.accent_color IS 'Cor de destaque/acento em formato hexadecimal';
COMMENT ON COLUMN public.companies.color_palette IS 'Array JSON de cores extraídas da logo';
COMMENT ON COLUMN public.companies.branding_updated_at IS 'Data da última atualização de branding';

-- 7. Habilitar Row Level Security (RLS)
ALTER TABLE public.companies ENABLE ROW LEVEL SECURITY;

-- 8. Criar políticas de acesso (RLS Policies)
-- Política: Usuários podem ver suas próprias empresas
DROP POLICY IF EXISTS "users_view_own_company" ON public.companies;
CREATE POLICY "users_view_own_company" 
ON public.companies FOR SELECT 
TO authenticated
USING (auth.uid() = user_id);

-- Política: Usuários podem inserir suas próprias empresas
DROP POLICY IF EXISTS "users_insert_own_company" ON public.companies;
CREATE POLICY "users_insert_own_company" 
ON public.companies FOR INSERT 
TO authenticated
WITH CHECK (auth.uid() = user_id);

-- Política: Usuários podem atualizar suas próprias empresas
DROP POLICY IF EXISTS "users_update_own_company" ON public.companies;
CREATE POLICY "users_update_own_company" 
ON public.companies FOR UPDATE 
TO authenticated
USING (auth.uid() = user_id)
WITH CHECK (auth.uid() = user_id);

-- 9. Criar bucket de storage para logos
INSERT INTO storage.buckets (id, name, public)
VALUES ('company-logos', 'company-logos', true)
ON CONFLICT (id) DO NOTHING;

-- 10. Criar políticas de storage para logos
DROP POLICY IF EXISTS "authenticated_upload_logos" ON storage.objects;
CREATE POLICY "authenticated_upload_logos"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'company-logos');

DROP POLICY IF EXISTS "public_read_logos" ON storage.objects;
CREATE POLICY "public_read_logos"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'company-logos');

DROP POLICY IF EXISTS "authenticated_update_logos" ON storage.objects;
CREATE POLICY "authenticated_update_logos"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'company-logos');

DROP POLICY IF EXISTS "authenticated_delete_logos" ON storage.objects;
CREATE POLICY "authenticated_delete_logos"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'company-logos');

-- =====================================================
-- VERIFICAÇÃO E MENSAGEM DE SUCESSO
-- =====================================================

DO $$
BEGIN
  RAISE NOTICE '✅ Tabela companies criada com sucesso!';
  RAISE NOTICE '✅ Campos de branding adicionados';
  RAISE NOTICE '✅ Triggers criados';
  RAISE NOTICE '✅ Índices criados';
  RAISE NOTICE '✅ Políticas RLS configuradas';
  RAISE NOTICE '✅ Storage bucket company-logos criado';
  RAISE NOTICE '';
  RAISE NOTICE '🎉 Tudo pronto! A tabela companies está configurada e pronta para uso.';
END $$;

-- Para verificar se funcionou, execute:
-- SELECT * FROM public.companies;
