# 🧪 Teste de Salvamento no Supabase

## Passo 1: Configurar o Supabase

### 1.1 Abra o SQL Editor no Supabase
1. Acesse seu projeto no Supabase Dashboard
2. Vá em **SQL Editor** (menu lateral esquerdo)
3. Clique em **"New query"**

### 1.2 Execute o Script de Setup
1. Copie todo o conteúdo do arquivo `SETUP_SUPABASE_COMPLETO.sql`
2. Cole no SQL Editor
3. Clique em **"Run"**
4. Aguarde a execução (deve mostrar mensagem de sucesso)

### 1.3 Verifique o Resultado
Você deve ver mensagens como:
```
✅ Bucket company-logos: 1 encontrado(s)
✅ Políticas de storage: 4 criada(s)
✅ Campos de branding: 6 de 6 necessários
🎉 TUDO CONFIGURADO COM SUCESSO!
```

## Passo 2: Testar na Aplicação

### 2.1 Acesse a Página de Personalização
1. Abra a aplicação no Replit Preview
2. Faça login (se necessário)
3. Clique em **"Administrador"** na tela inicial
4. No menu lateral, clique em **"Personalização"**

### 2.2 Faça Upload da Logo
1. Clique em **"Clique para enviar logo"**
2. Selecione uma imagem (PNG, JPG ou SVG, máximo 5MB)
3. Aguarde o upload e extração automática de cores
4. Você verá 4 **Sugestões de Paleta** aparecerem

### 2.3 Escolha uma Paleta
1. Clique em qualquer uma das 4 variações de paleta
2. Observe:
   - ✨ Toast de confirmação aparecendo
   - ✨ Campos de cor atualizando com animação
   - ✨ Preview sendo atualizado

### 2.4 Salve as Alterações
1. Clique no botão **"Salvar Alterações"** (roxo, no canto superior direito)
2. Aguarde o processamento
3. Você deve ver:
   - Toast de sucesso: "Personalização salva com sucesso!"
   - Botão "Salvar Alterações" ficando desabilitado (sem mudanças pendentes)

## Passo 3: Verificar no Supabase

### 3.1 Abra o Table Editor
1. No Supabase Dashboard, vá em **Table Editor**
2. Selecione a tabela **"companies"**

### 3.2 Verifique os Dados Salvos
Você deve ver **1 registro** com:
- ✅ **company_name**: Nome da empresa
- ✅ **user_id**: ID do usuário autenticado
- ✅ **primary_color**: Cor primária escolhida (ex: #432818)
- ✅ **secondary_color**: Cor secundária (ex: #99582a)
- ✅ **accent_color**: Cor de destaque (ex: #bb9457)
- ✅ **logo_url**: URL da logo no storage
- ✅ **color_palette**: Array JSON com todas as cores extraídas
- ✅ **branding_updated_at**: Data/hora do salvamento
- ✅ **created_at**: Data de criação
- ✅ **updated_at**: Data de atualização

### 3.3 Verificar o Storage
1. Vá em **Storage** no menu lateral
2. Clique no bucket **"company-logos"**
3. Você deve ver sua logo salva com nome tipo:
   - `{company-id}-logo-{timestamp}.{extensão}`

## Passo 4: Teste de Atualização

### 4.1 Modifique as Cores
1. Volte para a página de Personalização
2. Clique em outra variação de paleta
3. Ou edite manualmente as cores nos campos

### 4.2 Salve Novamente
1. Clique em "Salvar Alterações"
2. Aguarde confirmação

### 4.3 Verifique Atualização
1. Volte ao Table Editor do Supabase
2. Atualize a página (F5)
3. Verifique que:
   - ✅ As cores foram atualizadas
   - ✅ **updated_at** mudou para data/hora atual
   - ✅ **branding_updated_at** também foi atualizado

## 📊 Estrutura Esperada dos Dados

### Exemplo de Registro na Tabela Companies:
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "user_id": "123e4567-e89b-12d3-a456-426614174000",
  "company_name": "Minha Empresa",
  "primary_color": "#432818",
  "secondary_color": "#99582a",
  "accent_color": "#bb9457",
  "logo_url": "https://xxx.supabase.co/storage/v1/object/public/company-logos/550e8400-logo-1234567890.png",
  "color_palette": [
    "#432818",
    "#99582a",
    "#bb9457",
    "#ffe6a7",
    "#6f4518",
    "#ffd8a8"
  ],
  "branding_updated_at": "2025-11-25T10:45:23.123Z",
  "created_at": "2025-11-25T10:30:00.000Z",
  "updated_at": "2025-11-25T10:45:23.123Z"
}
```

## ✅ Checklist de Validação

- [ ] Script SQL executado com sucesso
- [ ] Bucket company-logos criado
- [ ] Upload de logo funcionando
- [ ] Extração de cores automática funcionando
- [ ] Paletas de sugestão aparecendo
- [ ] Aplicação de paleta atualizando campos
- [ ] Botão "Salvar Alterações" funcionando
- [ ] Toast de sucesso aparecendo
- [ ] Dados visíveis na tabela companies do Supabase
- [ ] Logo visível no Storage do Supabase
- [ ] Atualização de dados funcionando

## 🐛 Troubleshooting

### Erro: "Empresa não encontrada"
**Solução**: A empresa será criada automaticamente na primeira vez que você acessar a página de Personalização.

### Erro: "Erro ao fazer upload da logo"
**Solução**: 
1. Verifique se o bucket company-logos existe no Storage
2. Execute novamente o script SQL
3. Verifique se as políticas de storage foram criadas

### Erro: "Erro ao salvar configurações"
**Solução**:
1. Abra o Console do navegador (F12)
2. Veja a mensagem de erro detalhada
3. Verifique se:
   - Você está autenticado
   - A tabela companies tem os campos necessários
   - As políticas RLS permitem update

### Dados não aparecem no Supabase
**Solução**:
1. Verifique se você está olhando o banco correto (development vs production)
2. Atualize a página do Table Editor
3. Verifique o filtro/query da tabela

## 📝 Notas Importantes

- **Segurança**: Row Level Security (RLS) está habilitado - apenas o dono pode ver/editar sua empresa
- **Storage**: As logos são públicas - qualquer um com a URL pode ver
- **Atualização**: O campo `updated_at` é atualizado automaticamente via trigger
- **Validação**: O frontend valida cores em formato hexadecimal (#RRGGBB)
- **Tamanho**: Logos limitadas a 5MB
- **Formatos**: PNG, JPG, SVG aceitos

---

**Data do Teste**: 25 de Novembro de 2025  
**Ambiente**: Replit + Supabase  
**Status**: ✅ Pronto para teste
