# ✅ Integração Realtime: Plataforma Revendedora ↔ Personalização

## 🎯 O que foi implementado

### 1. Conexão com Tabela `companies`
A plataforma revendedora agora carrega automaticamente os dados de branding da tabela `companies` do Supabase.

**Arquivo:** `src/hooks/useBranding.ts`
- Carrega: logo, nome da empresa, cores primária/secundária/destaque
- Aplica automaticamente as cores como CSS variables
- Funciona sem necessidade de ID (usa o primeiro registro da tabela)

### 2. Monitoramento em Tempo Real (Supabase Realtime)
Implementado subscription para detectar mudanças na tabela `companies` automaticamente.

**Como funciona:**
```typescript
// Subscribe para mudanças
supabase
  .channel('companies_changes')
  .on('postgres_changes', {
    event: '*',  // INSERT, UPDATE, DELETE
    schema: 'public',
    table: 'companies'
  }, (payload) => {
    // Recarrega branding automaticamente
    fetchBranding();
  })
  .subscribe();
```

### 3. Aplicação Automática do Branding
**Onde é aplicado:**
- ✅ **Nome da empresa:** Aparece no sidebar da plataforma revendedora
- ✅ **Logo:** Exibida no topo do sidebar (se enviada)
- ✅ **Cor primária:** Botões, links, destaques
- ✅ **Cor secundária:** Elementos de fundo
- ✅ **Cor de destaque:** Elementos especiais

## 🧪 Como Testar o Tempo Real

### Teste Manual (Recomendado)

1. **Abra 2 abas do navegador:**
   - **Aba 1:** Plataforma Revendedora → `/reseller/dashboard`
   - **Aba 2:** Página de Personalização → `/admin/branding`

2. **Na Aba 2 (Admin - Personalização):**
   - Altere a **Cor Primária** (ex: mude de roxo para azul)
   - Ou altere o **Nome da Empresa**
   - Clique em **"Salvar Alterações"**

3. **Observe a Aba 1 (Revendedor):**
   - ⚡ A mudança deve aparecer **AUTOMATICAMENTE** sem recarregar a página!
   - O nome no sidebar deve atualizar
   - As cores devem mudar instantaneamente

### Verificando os Logs

Abra o Console do Navegador (F12) e procure por:

```
[useBranding] 🔥 REALTIME UPDATE RECEIVED: {...}
[useBranding] Reloading branding...
[useBranding] ✅ Branding loaded: {...}
```

Se aparecer esses logs, o Realtime está funcionando perfeitamente!

## 📊 Fluxo de Dados

```
┌─────────────────────────┐
│  Admin - Personalização │
│   /admin/branding       │
└───────────┬─────────────┘
            │
            │ 1. Usuário altera cores/logo
            │ 2. Clica em "Salvar"
            ▼
┌─────────────────────────┐
│   Supabase (companies)  │ ← UPDATE na tabela
└───────────┬─────────────┘
            │
            │ 3. Supabase Realtime dispara evento
            │
            ▼
┌─────────────────────────┐
│ useBranding Hook        │ ← Escuta eventos via subscription
│ (Plataforma Revendedora)│
└───────────┬─────────────┘
            │
            │ 4. Recarrega dados
            │ 5. Aplica CSS variables
            ▼
┌─────────────────────────┐
│ Interface atualiza      │ ← Mudança visível IMEDIATAMENTE
│ automaticamente         │
└─────────────────────────┘
```

## 🔍 Arquivos Modificados

### Hook de Branding (Com Realtime)
**`src/hooks/useBranding.ts`**
- Carregamento inicial dos dados
- Subscription para eventos UPDATE/INSERT/DELETE
- Aplicação automática de cores via CSS variables
- Logs detalhados para debug

### Layout da Plataforma Revendedora
**`src/layouts/ResellerLayout.tsx`**
- Usa o hook `useBranding()`
- Passa nome da empresa e logo para o `AppSidebar`
- Loading state enquanto carrega

### Página de Personalização
**`src/pages/admin/Branding.tsx`**
- Interface para alterar cores e logo
- Salva na tabela `companies` do Supabase
- Atualiza `branding_updated_at` e `updated_at`

## 🎨 CSS Variables Aplicadas

O hook aplica automaticamente estas variáveis CSS:

```css
--primary: [cor primária em HSL]
--sidebar-primary: [cor primária em HSL]
--sidebar-ring: [cor primária em HSL]
--secondary: [cor secundária em HSL]
--accent: [cor de destaque em HSL]
```

## ✅ Status de Implementação

- ✅ Conexão com tabela `companies`
- ✅ Hook customizado `useBranding`
- ✅ Supabase Realtime configurado
- ✅ Aplicação automática de cores
- ✅ Logo e nome no sidebar
- ✅ Logs de debug implementados
- ✅ Funciona sem autenticação (demo mode)

## 🚀 Próximos Passos (Opcional)

1. **Multi-tenant:** Filtrar por `company_id` específico
2. **Cache:** Implementar cache local para reduzir requisições
3. **Animações:** Adicionar transições suaves ao mudar cores
4. **Preview em tempo real:** Mostrar mudanças antes de salvar
