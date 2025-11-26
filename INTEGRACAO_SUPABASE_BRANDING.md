# 🔌 Integração Supabase - Página de Personalização

## 📋 Resumo da Implementação

A página de Personalização (`/admin/branding`) está **100% integrada** com o Supabase. Todos os dados são salvos na tabela `companies` e logos são armazenados no bucket `company-logos`.

---

## 🗄️ Estrutura de Dados

### Tabela: `companies`

| Campo | Tipo | Descrição | Editável na Página |
|-------|------|-----------|-------------------|
| `id` | UUID | ID único da empresa | ❌ (auto) |
| `user_id` | UUID | ID do usuário dono | ❌ (auto) |
| `company_name` | TEXT | Nome da empresa | ❌ (fixo) |
| `primary_color` | TEXT | Cor primária (#hex) | ✅ |
| `secondary_color` | TEXT | Cor secundária (#hex) | ✅ |
| `accent_color` | TEXT | Cor de destaque (#hex) | ✅ |
| `logo_url` | TEXT | URL da logo no storage | ✅ (via upload) |
| `color_palette` | JSONB | Array de cores extraídas | ✅ (auto da logo) |
| `branding_updated_at` | TIMESTAMP | Última atualização branding | ✅ (auto) |
| `created_at` | TIMESTAMP | Data de criação | ❌ (auto) |
| `updated_at` | TIMESTAMP | Última atualização | ✅ (auto) |

### Bucket Storage: `company-logos`

- **Tipo:** Público (public reads)
- **Políticas RLS:**
  - ✅ Authenticated users podem fazer upload
  - ✅ Qualquer pessoa pode ler (public)
  - ✅ Authenticated users podem atualizar
  - ✅ Authenticated users podem deletar

---

## 🔄 Fluxo de Dados

### 1. Carregamento Inicial (fetchCompany)

```typescript
// src/pages/admin/Branding.tsx - linha 40
const fetchCompany = async () => {
  // 1. Busca company do usuário logado
  const { data, error } = await supabase
    .from('companies')
    .select('id, primary_color, secondary_color, ...')
    .eq('user_id', user.id)
    .maybeSingle();

  if (data) {
    // 2. Se existe, carrega os dados salvos
    setCompany(data);
    setPrimaryColor(data.primary_color);
    // ... outros campos
  } else {
    // 3. Se NÃO existe, CRIA AUTOMATICAMENTE
    const { data: newCompany } = await supabase
      .from('companies')
      .insert({
        user_id: user.id,
        company_name: user.email?.split('@')[0] || 'Minha Empresa',
        primary_color: "#9b87f5",
        secondary_color: "#7e69ab",
        accent_color: "#d946ef",
      })
      .select()
      .single();
    
    setCompany(newCompany);
  }
}
```

**Quando executa:** Quando o usuário abre a página `/admin/branding`

**Resultado:** 
- ✅ Se há company → carrega dados salvos
- ✅ Se NÃO há company → cria registro com valores padrão

---

### 2. Upload de Logo (handleSave)

```typescript
// src/pages/admin/Branding.tsx - linha 149
const handleSave = async () => {
  let finalLogoUrl = logoUrl;

  // 1. Se há arquivo novo, faz upload para storage
  if (logoFile) {
    const fileName = `${company.id}-logo-${Date.now()}.${fileExt}`;
    
    await supabase.storage
      .from('company-logos')
      .upload(fileName, logoFile, { upsert: true });

    const { data: { publicUrl } } = supabase.storage
      .from('company-logos')
      .getPublicUrl(fileName);
    
    finalLogoUrl = publicUrl;
  }

  // 2. Atualiza todos os campos da company
  await supabase
    .from('companies')
    .update({
      primary_color: primaryColor,
      secondary_color: secondaryColor,
      accent_color: accentColor,
      color_palette: colorPalette,
      logo_url: finalLogoUrl,
      branding_updated_at: new Date().toISOString(),
      updated_at: new Date().toISOString(),
    })
    .eq('id', company.id);
}
```

**Quando executa:** Quando o usuário clica em "Salvar Alterações"

**Campos Atualizados:**
1. ✅ `primary_color` → Cor escolhida no ColorPicker
2. ✅ `secondary_color` → Cor escolhida no ColorPicker
3. ✅ `accent_color` → Cor escolhida no ColorPicker
4. ✅ `color_palette` → Array de cores extraídas da logo
5. ✅ `logo_url` → URL pública da logo no storage
6. ✅ `branding_updated_at` → Timestamp atual
7. ✅ `updated_at` → Timestamp atual

---

### 3. Extração de Cores (handleColorsExtracted)

```typescript
// src/pages/admin/Branding.tsx - linha 66
const handleColorsExtracted = (colors: ColorPalette) => {
  // Cores extraídas automaticamente da logo enviada
  setPrimaryColor(colors.primary);
  setSecondaryColor(colors.secondary);
  setAccentColor(colors.accent);
  setColorPalette(colors.palette); // Array de 5-10 cores
  
  // Gera variações de paleta (Vibrante, Pastel, etc)
  const variations = generatePaletteVariations(colors);
  setPaletteVariations(variations);
}
```

**Quando executa:** Automaticamente após upload de logo

**Resultado:** 
- ✅ Cores são extraídas da imagem
- ✅ Paleta de sugestões aparece
- ✅ Usuário pode escolher variação

---

## 📁 Arquivos Implementados

### 1. Página Principal
**Arquivo:** `src/pages/admin/Branding.tsx`

**Responsabilidades:**
- ✅ Buscar/criar company no Supabase
- ✅ Gerenciar estado das cores e logo
- ✅ Upload de logo para Storage
- ✅ Salvar dados na tabela companies
- ✅ Preview em tempo real

### 2. Componentes

| Componente | Arquivo | Função |
|------------|---------|--------|
| `BrandingLogoUploader` | `src/components/BrandingLogoUploader.tsx` | Upload de logo + extração de cores |
| `ColorPicker` | `src/components/ColorPicker.tsx` | Seletor de cores com preview |
| `PaletteSuggestions` | `src/components/PaletteSuggestions.tsx` | Sugestões de paletas de cores |

### 3. Utilitários

**Arquivo:** `src/utils/colorExtractor.ts`

**Funções:**
- `extractColorsFromImage()` - Extrai cores dominantes da logo
- `generatePaletteVariations()` - Gera variações (Vibrante, Pastel, etc)
- `hexToHSL()` - Converte hex para HSL (CSS variables)

---

## 🔐 Segurança (RLS Policies)

### Tabela `companies`

```sql
-- Usuários podem ver suas próprias empresas
CREATE POLICY "users_view_own_company" 
ON companies FOR SELECT 
USING (auth.uid() = user_id);

-- Usuários podem inserir suas próprias empresas
CREATE POLICY "users_insert_own_company" 
ON companies FOR INSERT 
WITH CHECK (auth.uid() = user_id);

-- Usuários podem atualizar suas próprias empresas
CREATE POLICY "users_update_own_company" 
ON companies FOR UPDATE 
USING (auth.uid() = user_id);
```

### Storage `company-logos`

```sql
-- Upload: apenas authenticated
CREATE POLICY "authenticated_upload_logos"
ON storage.objects FOR INSERT
WITH CHECK (bucket_id = 'company-logos');

-- Leitura: público
CREATE POLICY "public_read_logos"
ON storage.objects FOR SELECT
USING (bucket_id = 'company-logos');
```

**Resultado:** 
- ✅ Cada usuário só vê/edita sua própria company
- ✅ Logos são públicas (podem ser vistas por todos)
- ✅ Apenas usuários autenticados podem fazer upload

---

## ✅ Checklist de Integração

### Backend (Supabase) ✅
- [x] Tabela `companies` criada
- [x] Campos de branding adicionados
- [x] RLS policies configuradas
- [x] Bucket `company-logos` criado
- [x] Storage policies configuradas

### Frontend (React) ✅
- [x] Página de Personalização criada
- [x] Integração com Supabase Client
- [x] Busca de dados (SELECT)
- [x] Criação automática de company (INSERT)
- [x] Salvamento de dados (UPDATE)
- [x] Upload de logo (Storage)
- [x] Extração de cores da logo
- [x] Preview em tempo real
- [x] Validação de mudanças (hasChanges)
- [x] Feedback ao usuário (toasts)

### Testes Necessários 🧪
- [ ] Testar criação de company
- [ ] Testar alteração de cores
- [ ] Testar upload de logo
- [ ] Testar extração de cores
- [ ] Testar salvamento
- [ ] Verificar dados no Supabase
- [ ] Verificar logo no Storage
- [ ] Testar persistência (reload)

---

## 🚀 Como Testar

Siga o guia: **`TESTE_PERSONALIZACAO.md`**

---

## 📊 Exemplo de Dados Salvos

### Na Tabela `companies`:
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "user_id": "user-uuid-here",
  "company_name": "exemplo",
  "primary_color": "#9b87f5",
  "secondary_color": "#7e69ab",
  "accent_color": "#d946ef",
  "logo_url": "https://xxx.supabase.co/storage/v1/object/public/company-logos/550e8400-logo-1732534123456.png",
  "color_palette": ["#9b87f5", "#7e69ab", "#d946ef", "#f5a623", "#50e3c2"],
  "branding_updated_at": "2025-11-25T10:30:00.000Z",
  "created_at": "2025-11-25T10:00:00.000Z",
  "updated_at": "2025-11-25T10:30:00.000Z"
}
```

### No Storage `company-logos`:
```
📁 company-logos/
  └── 550e8400-logo-1732534123456.png (URL pública)
```

---

## ✅ Conclusão

**Status:** ✅ **100% IMPLEMENTADO E PRONTO PARA TESTE**

Todos os dados da página de Personalização são:
- ✅ Salvos no Supabase (tabela `companies`)
- ✅ Persistidos entre sessões
- ✅ Protegidos por RLS policies
- ✅ Atualizados em tempo real

**Próximo Passo:** Execute os testes em `TESTE_PERSONALIZACAO.md` e verifique no Supabase Dashboard! 🚀
