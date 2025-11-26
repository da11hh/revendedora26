# Tabela de Personalização (Branding) - UP Vendas

## Resumo
Todos os dados de personalização da página **Admin > Personalização** são salvos na tabela `companies` do Supabase.

## Estrutura da Tabela `companies`

### Campos de Personalização (Branding)

```sql
-- Tabela: public.companies
-- Campos relacionados à personalização da plataforma

id                    UUID PRIMARY KEY DEFAULT gen_random_uuid()
user_id               UUID NOT NULL REFERENCES auth.users(id)
company_name          TEXT NOT NULL
trading_name          TEXT
cnpj                  TEXT

-- 🎨 CAMPOS DE BRANDING/PERSONALIZAÇÃO
logo_url              TEXT                    -- URL pública da logo (armazenada no bucket 'company-logos')
primary_color         TEXT DEFAULT '#000000'  -- Cor primária (hex) - botões principais, links, destaques
secondary_color       TEXT DEFAULT '#ffffff'  -- Cor secundária (hex) - elementos secundários, backgrounds
accent_color          TEXT DEFAULT '#d946ef'  -- Cor de destaque (hex) - elementos especiais, highlights
color_palette         JSONB DEFAULT '[]'      -- Array de cores extraídas da logo ['#hex1', '#hex2', ...]
branding_updated_at   TIMESTAMP WITH TIME ZONE DEFAULT NOW()  -- Última atualização da personalização

-- Outros campos da tabela
subdomain             TEXT
plan_type             plan_type DEFAULT 'basic'
payment_gateway       TEXT
gateway_credentials   JSONB
commission_settings   JSONB
minimum_withdrawal    NUMERIC(10,2) DEFAULT 50.00
withdrawal_fee_percentage NUMERIC(5,2) DEFAULT 0
withdrawal_fee_fixed  NUMERIC(10,2) DEFAULT 0
is_active             BOOLEAN DEFAULT true
created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
updated_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
```

## Campos Detalhados

| Campo | Tipo | Descrição | Exemplo |
|-------|------|-----------|---------|
| **logo_url** | TEXT | URL pública da logo armazenada no Supabase Storage (bucket: `company-logos`) | `https://xxx.supabase.co/storage/v1/object/public/company-logos/abc-123.png` |
| **primary_color** | TEXT | Cor primária em formato hexadecimal. Usada em botões principais, links e elementos de destaque | `#9b87f5` |
| **secondary_color** | TEXT | Cor secundária em formato hexadecimal. Usada em elementos secundários e backgrounds | `#7e69ab` |
| **accent_color** | TEXT | Cor de destaque/acento em formato hexadecimal. Usada para chamar atenção em elementos especiais | `#d946ef` |
| **color_palette** | JSONB | Array JSON com todas as cores extraídas automaticamente da logo | `["#9b87f5", "#7e69ab", "#d946ef", "#f59e0b"]` |
| **branding_updated_at** | TIMESTAMP | Data e hora da última atualização das configurações de personalização | `2024-11-24 10:30:00+00` |

## Storage Bucket para Logos

```sql
-- Bucket: company-logos
-- Configuração: público (public: true)
-- Caminho: storage.buckets
```

### Políticas de Acesso (RLS)

```sql
-- Upload de logos: apenas usuários autenticados
CREATE POLICY "authenticated_upload_logos"
ON storage.objects FOR INSERT
TO authenticated
WITH CHECK (bucket_id = 'company-logos');

-- Leitura de logos: acesso público
CREATE POLICY "public_read_logos"
ON storage.objects FOR SELECT
TO public
USING (bucket_id = 'company-logos');

-- Atualização de logos: apenas usuários autenticados
CREATE POLICY "authenticated_update_logos"
ON storage.objects FOR UPDATE
TO authenticated
USING (bucket_id = 'company-logos');

-- Exclusão de logos: apenas usuários autenticados
CREATE POLICY "authenticated_delete_logos"
ON storage.objects FOR DELETE
TO authenticated
USING (bucket_id = 'company-logos');
```

## Fluxo de Funcionamento

### 1. Upload da Logo
1. Usuário faz upload do arquivo de imagem (PNG, JPG, SVG - máx 5MB)
2. Arquivo é armazenado no bucket `company-logos` com nome: `{company_id}-logo-{timestamp}.{ext}`
3. URL pública é gerada automaticamente pelo Supabase
4. Cores são extraídas automaticamente da imagem usando a biblioteca ColorThief

### 2. Extração de Cores
1. Sistema processa a imagem e extrai paleta de cores dominantes
2. Define automaticamente:
   - **primary_color**: cor mais dominante
   - **secondary_color**: segunda cor mais dominante
   - **accent_color**: cor de destaque/contraste
3. Armazena todas as cores extraídas em **color_palette**
4. Usuário pode escolher variações de paleta sugeridas ou ajustar manualmente

### 3. Aplicação das Cores
1. Cores são convertidas de HEX para HSL
2. Aplicadas como variáveis CSS no root do documento
3. Interface atualiza em tempo real (preview)
4. Ao salvar, cores são persistidas na tabela `companies`

### 4. Salvamento
```typescript
// Exemplo de salvamento (extraído de src/pages/admin/Branding.tsx)
await supabase
  .from('companies')
  .update({
    primary_color: primaryColor,        // "#9b87f5"
    secondary_color: secondaryColor,    // "#7e69ab"
    accent_color: accentColor,          // "#d946ef"
    color_palette: colorPalette,        // ["#9b87f5", "#7e69ab", ...]
    logo_url: finalLogoUrl,             // "https://..."
    branding_updated_at: new Date().toISOString(),
    updated_at: new Date().toISOString(),
  })
  .eq('id', company.id);
```

## Consultas SQL Úteis

### Ver personalização de uma empresa
```sql
SELECT 
  id,
  company_name,
  logo_url,
  primary_color,
  secondary_color,
  accent_color,
  color_palette,
  branding_updated_at
FROM public.companies
WHERE id = 'UUID_DA_EMPRESA';
```

### Atualizar cores manualmente
```sql
UPDATE public.companies
SET 
  primary_color = '#9b87f5',
  secondary_color = '#7e69ab',
  accent_color = '#d946ef',
  color_palette = '["#9b87f5", "#7e69ab", "#d946ef"]'::jsonb,
  branding_updated_at = NOW(),
  updated_at = NOW()
WHERE id = 'UUID_DA_EMPRESA';
```

### Resetar para cores padrão
```sql
UPDATE public.companies
SET 
  primary_color = '#000000',
  secondary_color = '#ffffff',
  accent_color = '#d946ef',
  color_palette = '[]'::jsonb,
  logo_url = NULL,
  branding_updated_at = NOW(),
  updated_at = NOW()
WHERE id = 'UUID_DA_EMPRESA';
```

## Script de Criação (Migration)

A tabela já foi criada pela migration principal, mas os campos de branding foram adicionados pela migration específica:

```sql
-- Migration: 20251124_setup_branding_and_commissions.sql

ALTER TABLE public.companies
ADD COLUMN IF NOT EXISTS accent_color TEXT DEFAULT '#d946ef',
ADD COLUMN IF NOT EXISTS color_palette JSONB DEFAULT '[]'::jsonb,
ADD COLUMN IF NOT EXISTS branding_updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW();

-- Criar bucket de storage
INSERT INTO storage.buckets (id, name, public)
VALUES ('company-logos', 'company-logos', true)
ON CONFLICT (id) DO NOTHING;
```

## Interface TypeScript

```typescript
// src/pages/admin/Branding.tsx
interface CompanyData {
  id: string;
  primary_color: string;      // Cor primária em HEX
  secondary_color: string;    // Cor secundária em HEX
  accent_color?: string;      // Cor de destaque em HEX
  logo_url?: string;          // URL da logo no Supabase Storage
  color_palette?: string[];   // Array de cores extraídas
  branding_updated_at?: string; // ISO timestamp
}
```

## Recursos da Página de Personalização

### Funcionalidades Implementadas:
✅ Upload de logo com preview  
✅ Extração automática de cores da logo  
✅ Sugestões de variações de paleta  
✅ Seletor de cor primária (color picker + input HEX)  
✅ Seletor de cor secundária  
✅ Seletor de cor de destaque  
✅ Preview em tempo real das cores  
✅ Botão para resetar alterações  
✅ Botão para pré-visualizar  
✅ Salvamento no Supabase com feedback visual  
✅ Conversão automática HEX → HSL para aplicação no CSS  

### Componentes Utilizados:
- `BrandingLogoUploader`: Gerencia upload e extração de cores
- `ColorPicker`: Seletor de cor com input manual e visual
- `PaletteSuggestions`: Mostra variações de paleta sugeridas

## Observações Importantes

1. **Storage Público**: O bucket `company-logos` é público para permitir acesso às logos sem autenticação
2. **Formato de Cores**: Todas as cores são armazenadas em formato hexadecimal (ex: `#9b87f5`)
3. **Validação**: O sistema valida o formato HEX antes de salvar
4. **Conversão HSL**: As cores são convertidas para HSL apenas na aplicação (CSS), não no banco
5. **Cache**: Logo uploads usam `cacheControl: 3600` (1 hora)
6. **Upsert**: Uploads de logo usam `upsert: true` para permitir substituição

## Status da Tabela

✅ **Tabela criada**: Sim (migration principal)  
✅ **Campos de branding adicionados**: Sim (migration de branding)  
✅ **Storage bucket criado**: Sim  
✅ **RLS policies configuradas**: Sim  
✅ **Integração com frontend**: Sim  
✅ **Funcionalidade completa**: Sim  

---

**Conclusão**: A tabela `companies` já está completamente configurada no Supabase para armazenar todos os dados de personalização da plataforma. Não é necessário criar uma nova tabela - basta usar os campos existentes.
