# 🧪 Guia de Teste - Página de Personalização

## ✅ Checklist de Testes

### Teste 1: Criar Registro Inicial
1. Acesse a página de Personalização: `/admin/branding`
2. **Verificar:** A página deve carregar sem erros
3. **Resultado Esperado:** Se não houver registro de company, um novo registro será criado automaticamente

### Teste 2: Alterar Cores Manualmente
1. **Cor Primária:**
   - Clique no seletor de cor primária
   - Escolha uma nova cor (ex: `#ff0000` - vermelho)
   - Verifique que o preview atualiza em tempo real

2. **Cor Secundária:**
   - Clique no seletor de cor secundária
   - Escolha uma nova cor (ex: `#0000ff` - azul)
   - Verifique que o preview atualiza

3. **Cor de Destaque:**
   - Clique no seletor de cor de destaque
   - Escolha uma nova cor (ex: `#00ff00` - verde)
   - Verifique que o preview atualiza

4. **Botão "Salvar Alterações" deve estar HABILITADO** (não mais cinza)

### Teste 3: Upload de Logo
1. Clique em "Clique para enviar logo"
2. Selecione uma imagem (PNG, JPG ou SVG - máximo 5MB)
3. **Verificar:** 
   - Preview da logo aparece
   - Cores são extraídas automaticamente
   - Paleta de sugestões aparece abaixo do upload
4. **Opção:** Clique em uma das variações de paleta sugeridas

### Teste 4: Salvar Dados
1. Clique no botão **"Salvar Alterações"**
2. **Verificar:**
   - Loading aparece (botão muda para "Salvando...")
   - Toast de sucesso aparece: "Personalização salva com sucesso!"
   - Botão "Salvar Alterações" fica DESABILITADO novamente

### Teste 5: Verificar no Supabase Dashboard

#### Como Acessar:
1. Vá para: https://app.supabase.com
2. Selecione seu projeto
3. Menu lateral: **Table Editor**
4. Selecione a tabela: **companies**

#### O que Verificar:
| Campo | O que Esperar |
|-------|---------------|
| `id` | UUID gerado automaticamente |
| `user_id` | UUID do usuário logado |
| `company_name` | Nome baseado no email ou "Minha Empresa" |
| `primary_color` | Cor que você escolheu (ex: #ff0000) |
| `secondary_color` | Cor que você escolheu (ex: #0000ff) |
| `accent_color` | Cor que você escolheu (ex: #00ff00) |
| `logo_url` | URL completa do storage (se fez upload) |
| `color_palette` | Array JSON com cores extraídas da logo |
| `branding_updated_at` | Data/hora de quando salvou |
| `created_at` | Data/hora de criação do registro |
| `updated_at` | Data/hora de última atualização |

### Teste 6: Verificar Storage de Logos

#### Como Acessar:
1. No Supabase Dashboard
2. Menu lateral: **Storage**
3. Bucket: **company-logos**

#### O que Verificar:
- ✅ Arquivo da logo foi enviado
- ✅ Nome do arquivo: `{company_id}-logo-{timestamp}.{ext}`
- ✅ Arquivo é público (pode clicar e visualizar)

### Teste 7: Recarregar Página (Persistência)
1. Atualize a página (F5)
2. **Verificar:**
   - Cores que você salvou estão carregadas
   - Logo que você enviou aparece
   - Paleta de cores está preservada

### Teste 8: Resetar Valores
1. Faça novas alterações nas cores
2. Clique em **"Resetar"**
3. **Verificar:**
   - Cores voltam para os valores salvos no banco
   - Logo volta para a última salva
   - Botão "Salvar Alterações" fica desabilitado

---

## 🐛 Possíveis Erros e Soluções

### Erro: "Empresa não encontrada"
**Causa:** Nenhum registro de company existe
**Solução:** Agora criamos automaticamente - recarregue a página

### Erro: "Erro ao fazer upload da logo"
**Causa:** Problema com permissões do storage
**Solução:** Verifique se as políticas RLS do bucket `company-logos` estão corretas

### Erro: "Erro ao salvar configurações"
**Causa:** Problema com RLS policies da tabela companies
**Solução:** Verifique se as policies `users_update_own_company` está criada

### Logo não aparece
**Causa:** URL do storage incorreta ou bucket não público
**Solução:** Verifique se o bucket `company-logos` está marcado como público

---

## ✅ Critérios de Sucesso

A integração está 100% funcional quando:

- [x] Página carrega sem erros
- [x] Registro de company é criado automaticamente se não existir
- [x] Cores podem ser alteradas e aparecem no preview
- [x] Upload de logo funciona e extrai cores
- [x] Botão "Salvar" salva todos os dados no Supabase
- [x] Dados aparecem na tabela `companies` do Supabase
- [x] Logo aparece no bucket `company-logos` do Storage
- [x] Recarregar a página mostra os dados salvos
- [x] Botão "Resetar" restaura os valores salvos

---

## 📊 Exemplo de Registro no Supabase

```json
{
  "id": "123e4567-e89b-12d3-a456-426614174000",
  "user_id": "user-uuid-here",
  "company_name": "exemplo",
  "primary_color": "#ff0000",
  "secondary_color": "#0000ff",
  "accent_color": "#00ff00",
  "logo_url": "https://xxxx.supabase.co/storage/v1/object/public/company-logos/123-logo-1234567890.png",
  "color_palette": ["#ff0000", "#00ff00", "#0000ff", "#ffff00", "#ff00ff"],
  "branding_updated_at": "2025-11-25T10:30:00.000Z",
  "created_at": "2025-11-25T10:00:00.000Z",
  "updated_at": "2025-11-25T10:30:00.000Z"
}
```

---

**Execute todos os testes acima e confirme se os dados estão sendo salvos corretamente no Supabase! 🚀**
