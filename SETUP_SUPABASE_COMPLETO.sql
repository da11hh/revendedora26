-- =====================================================
-- SETUP COMPLETO SUPABASE - UP VENDAS
-- Execute este script no Supabase SQL Editor
-- =====================================================

-- 1. Criar bucket de storage para logos (se não existir)
INSERT INTO storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
VALUES (
  'company-logos',
  'company-logos',
  true,
  5242880, -- 5MB
  ARRAY['image/png', 'image/jpeg', 'image/jpg', 'image/svg+xml']::text[]
)
ON CONFLICT (id) DO UPDATE SET
  public = true,
  file_size_limit = 5242880,
  allowed_mime_types = ARRAY['image/png', 'image/jpeg', 'image/jpg', 'image/svg+xml']::text[];

-- 2. Criar políticas de storage para company-logos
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

-- 3. Verificar/Adicionar campos de branding na tabela companies (se necessário)
DO $$
BEGIN
    -- Adicionar campo primary_color se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'primary_color'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN primary_color TEXT DEFAULT '#9b87f5';
    END IF;

    -- Adicionar campo secondary_color se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'secondary_color'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN secondary_color TEXT DEFAULT '#7e69ab';
    END IF;

    -- Adicionar campo accent_color se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'accent_color'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN accent_color TEXT DEFAULT '#d946ef';
    END IF;

    -- Adicionar campo logo_url se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'logo_url'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN logo_url TEXT;
    END IF;

    -- Adicionar campo color_palette se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'color_palette'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN color_palette JSONB DEFAULT '[]'::jsonb;
    END IF;

    -- Adicionar campo branding_updated_at se não existir
    IF NOT EXISTS (
        SELECT 1 FROM information_schema.columns 
        WHERE table_schema = 'public' 
        AND table_name = 'companies' 
        AND column_name = 'branding_updated_at'
    ) THEN
        ALTER TABLE public.companies ADD COLUMN branding_updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();
    END IF;
END $$;

-- 4. Verificação final
DO $$
DECLARE
    bucket_count INTEGER;
    storage_policies_count INTEGER;
    branding_fields_count INTEGER;
BEGIN
    -- Verificar bucket
    SELECT COUNT(*) INTO bucket_count
    FROM storage.buckets
    WHERE name = 'company-logos';

    -- Verificar políticas de storage
    SELECT COUNT(*) INTO storage_policies_count
    FROM pg_policies
    WHERE tablename = 'objects'
    AND schemaname = 'storage'
    AND policyname LIKE '%logos%';

    -- Verificar campos de branding
    SELECT COUNT(*) INTO branding_fields_count
    FROM information_schema.columns
    WHERE table_schema = 'public'
    AND table_name = 'companies'
    AND column_name IN ('primary_color', 'secondary_color', 'accent_color', 'logo_url', 'color_palette', 'branding_updated_at');

    RAISE NOTICE '';
    RAISE NOTICE '=== SETUP COMPLETO ===';
    RAISE NOTICE '';
    RAISE NOTICE '✅ Bucket company-logos: % encontrado(s)', bucket_count;
    RAISE NOTICE '✅ Políticas de storage: % criada(s)', storage_policies_count;
    RAISE NOTICE '✅ Campos de branding: % de 6 necessários', branding_fields_count;
    RAISE NOTICE '';
    
    IF bucket_count > 0 AND storage_policies_count >= 4 AND branding_fields_count = 6 THEN
        RAISE NOTICE '🎉 TUDO CONFIGURADO COM SUCESSO!';
        RAISE NOTICE '';
        RAISE NOTICE '📋 Próximos passos:';
        RAISE NOTICE '1. Acesse a página de Personalização no app';
        RAISE NOTICE '2. Faça upload de uma logo';
        RAISE NOTICE '3. Escolha uma paleta de cores';
        RAISE NOTICE '4. Clique em "Salvar Alterações"';
        RAISE NOTICE '5. Os dados serão salvos na tabela companies!';
    ELSE
        RAISE WARNING '⚠️ Configuração incompleta. Verifique os erros acima.';
    END IF;
END $$;

-- 5. Mostrar estrutura da tabela companies
SELECT 
    column_name,
    data_type,
    column_default,
    is_nullable
FROM information_schema.columns
WHERE table_schema = 'public'
AND table_name = 'companies'
AND column_name IN ('id', 'user_id', 'company_name', 'primary_color', 'secondary_color', 'accent_color', 'logo_url', 'color_palette', 'branding_updated_at', 'created_at', 'updated_at')
ORDER BY ordinal_position;
