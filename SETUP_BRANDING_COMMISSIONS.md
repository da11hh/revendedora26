# 📋 Configuração das Tabelas de Personalização e Comissões no Supabase

Este guia explica como criar e configurar as tabelas necessárias para as funcionalidades de **Personalização (Branding)** e **Configuração de Comissões** no seu projeto Supabase.

## 🎯 O que será criado

### 1. Campos de Branding na tabela `companies`
- `accent_color` - Cor de destaque (terciária)
- `color_palette` - Array com paleta completa de cores extraídas da logo
- `branding_updated_at` - Data/hora da última atualização de branding

### 2. Tabela `commission_config`
Armazena as configurações de comissões dinâmicas baseadas em volume de vendas:
- `id` - Identificador (default: 'default')
- `company_id` - Referência para a empresa (opcional)
- `use_dynamic_tiers` - Habilita/desabilita comissões dinâmicas
- `sales_tiers` - Array JSON com as faixas de comissão
- `created_at` / `updated_at` - Timestamps

### 3. Storage Bucket `company-logos`
Bucket público para armazenar logos das empresas com políticas de segurança configuradas.

---

## 🚀 Como Executar

### **Passo 1: Acessar o Supabase SQL Editor**

1. Acesse [Supabase Dashboard](https://app.supabase.com)
2. Selecione seu projeto: **axrvyrpefpntacuibyds**
3. No menu lateral, clique em **SQL Editor**
4. Clique em **New Query**

### **Passo 2: Executar a Migração**

1. Abra o arquivo: `supabase/migrations/20251124_setup_branding_and_commissions.sql`
2. Copie **TODO** o conteúdo do arquivo
3. Cole no SQL Editor do Supabase
4. Clique em **Run** ou pressione `Ctrl + Enter`

### **Passo 3: Verificar a Execução**

Você deve ver uma mensagem de sucesso similar a:

```
NOTICE:  ✓ Branding fields added to companies table
NOTICE:  ✓ Commission configuration table created
NOTICE:  ✓ Storage bucket for logos created
NOTICE:  ✓ RLS policies applied
NOTICE:  
NOTICE:  Migration completed successfully!
```

---

## ✅ Verificação

Execute estas queries para confirmar que tudo foi criado corretamente:

### Verificar campos de branding:
```sql
SELECT 
  column_name, 
  data_type, 
  column_default
FROM information_schema.columns
WHERE table_name = 'companies'
  AND column_name IN ('accent_color', 'color_palette', 'branding_updated_at');
```

### Verificar tabela de comissões:
```sql
SELECT * FROM commission_config;
```

### Verificar storage bucket:
```sql
SELECT * FROM storage.buckets WHERE id = 'company-logos';
```

---

## 📊 Estrutura de Dados

### Exemplo de `color_palette` (JSONB):
```json
["#9b87f5", "#7e69ab", "#d946ef", "#8b5cf6", "#6366f1"]
```

### Exemplo de `sales_tiers` (JSONB):
```json
[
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
  }
]
```

---

## 🔒 Segurança (RLS)

As seguintes políticas de segurança foram aplicadas:

### Tabela `commission_config`:
- ✅ Usuários autenticados podem ler configurações
- ✅ Usuários autenticados podem atualizar configurações
- ✅ Usuários autenticados podem inserir novas configurações

### Storage `company-logos`:
- ✅ Usuários autenticados podem fazer upload de logos
- ✅ Qualquer pessoa pode visualizar logos (bucket público)
- ✅ Usuários autenticados podem atualizar/deletar logos

---

## 🎨 Como Usar

### 1. Página de Personalização (`/admin/branding`)

1. Faça upload da logo da empresa
2. O sistema extrai automaticamente 4 variações de paleta de cores
3. Escolha uma variação ou ajuste manualmente as cores
4. Clique em "Salvar Alterações"

**Dados salvos na tabela `companies`:**
- `logo_url` - URL da logo no Storage
- `primary_color`, `secondary_color`, `accent_color` - Cores selecionadas
- `color_palette` - Array completo de cores extraídas
- `branding_updated_at` - Timestamp da atualização

### 2. Página de Comissões (`/admin/commission-config`)

1. Configure as faixas de comissão por volume de vendas
2. Defina percentuais para revendedor e empresa
3. Ative/desative comissões dinâmicas
4. Salve as configurações

**Dados salvos na tabela `commission_config`:**
- `use_dynamic_tiers` - true/false
- `sales_tiers` - Array com todas as faixas configuradas

---

## 🔄 Aplicação Automática

### Branding na Plataforma Revendedora
A logo e cores são aplicadas automaticamente através do hook `useBranding`:
- Logo aparece no sidebar
- Cores são aplicadas via CSS variables (--primary, --secondary, --accent)
- Atualização em tempo real com Supabase Realtime

### Comissões Dinâmicas
O cálculo de comissões é feito automaticamente pela Edge Function `calculate-commission`:
- Calcula volume mensal do revendedor
- Identifica faixa aplicável
- Aplica percentuais corretos no split de pagamento

---

## 🆘 Troubleshooting

### Erro: "relation 'companies' does not exist"
Execute primeiro a migração principal:
```bash
supabase/migrations/20251123174554_remix_migration_from_pg_dump.sql
```

### Erro: "bucket 'company-logos' already exists"
Normal se o bucket já foi criado. A migração usa `ON CONFLICT DO NOTHING`.

### Erro: "permission denied"
Certifique-se de estar usando uma conta com permissões de admin no Supabase.

---

## 📚 Referências

- [Documentação Supabase - Database Migrations](https://supabase.com/docs/guides/deployment/database-migrations)
- [Documentação Supabase - Storage](https://supabase.com/docs/guides/storage)
- [Documentação Supabase - Row Level Security](https://supabase.com/docs/guides/auth/row-level-security)

---

✅ **Pronto!** Após executar a migração, as páginas de Personalização e Comissões estarão totalmente funcionais e salvando dados no Supabase.
