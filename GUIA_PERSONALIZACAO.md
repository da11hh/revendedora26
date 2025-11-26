# 🎨 Guia Completo de Personalização - UP Vendas

## 📋 Passo 1: Executar SQL no Supabase

Antes de usar a personalização, você precisa adicionar as novas colunas ao banco de dados.

### Instruções:

1. **Abra o Supabase**: Acesse https://supabase.com/dashboard
2. **Vá para SQL Editor**: Clique em "SQL Editor" no menu lateral esquerdo
3. **Cole o SQL abaixo** e clique em "Run" (ou pressione Ctrl+Enter):

```sql
-- Script SQL para adicionar novos campos de personalização à tabela companies
ALTER TABLE companies 
  ADD COLUMN IF NOT EXISTS background_color TEXT DEFAULT '#ffffff',
  ADD COLUMN IF NOT EXISTS sidebar_background TEXT DEFAULT '#1a1a1a',
  ADD COLUMN IF NOT EXISTS sidebar_text TEXT DEFAULT '#ffffff',
  ADD COLUMN IF NOT EXISTS button_color TEXT DEFAULT '#9b87f5',
  ADD COLUMN IF NOT EXISTS button_text_color TEXT DEFAULT '#ffffff',
  ADD COLUMN IF NOT EXISTS text_color TEXT DEFAULT '#000000',
  ADD COLUMN IF NOT EXISTS heading_color TEXT DEFAULT '#1a1a1a',
  ADD COLUMN IF NOT EXISTS selected_item_color TEXT DEFAULT '#9b87f5',
  ADD COLUMN IF NOT EXISTS logo_size TEXT DEFAULT 'medium',
  ADD COLUMN IF NOT EXISTS logo_position TEXT DEFAULT 'left';
```

4. **Recarregue a página** de Personalização no seu navegador

---

## 🎨 Funcionalidades Disponíveis

### 1. **Upload de Logo**
- Faça upload da logo da empresa
- Formatos aceitos: PNG, JPG, SVG
- Tamanho máximo: 5MB
- As cores são extraídas automaticamente da logo

### 2. **Controles da Logo**

#### Tamanho da Logo:
- ⚪ **Pequeno** (32px) - Ideal para menus compactos
- ⚪ **Médio** (48px) - Tamanho recomendado
- ⚪ **Grande** (64px) - Para destaque visual

#### Posicionamento da Logo:
- ⚪ **Esquerda** - Alinhamento padrão
- ⚪ **Centro** - Logo centralizada
- ⚪ **Direita** - Alinhamento à direita

### 3. **Cores Principais**
- **Cor Primária**: Cor principal da marca
- **Cor Secundária**: Cor de suporte
- **Cor de Destaque**: Para chamadas de atenção

### 4. **Cores de Fundo e Superfícies**
- **Fundo Geral**: Cor de fundo principal da aplicação
- **Fundo da Barra Lateral**: Cor do menu lateral

### 5. **Cores de Texto**
- **Texto Geral**: Cor do texto comum
- **Títulos**: Cor dos títulos e cabeçalhos
- **Texto da Barra Lateral**: Cor do texto no menu

### 6. **Cores de Botões e Seleção**
- **Cor dos Botões**: Cor de fundo dos botões principais
- **Texto dos Botões**: Cor do texto dentro dos botões
- **Itens Selecionados**: Cor para itens selecionados no menu

---

## 👁️ Preview em Tempo Real

Na parte inferior da página, você verá um **preview completo** mostrando:

1. **Sidebar simulada** com:
   - Logo (com tamanho e posição aplicados)
   - Itens de menu
   - Item selecionado destacado

2. **Área de conteúdo** com:
   - Título (com cor de heading)
   - Texto (com cor de texto)
   - Botões com as cores aplicadas

3. **Exemplos de botões**:
   - Botão Primário
   - Botão Destrutivo
   - Botão Outline

---

## ✅ Como Testar

### Teste de Cores:
1. Mude a **Cor dos Botões** para azul claro (por exemplo: `#87CEEB`)
2. Observe o preview atualizar **instantaneamente**
3. Veja o botão com a nova cor aplicada

### Teste de Logo:
1. Faça upload de uma logo
2. Escolha o **tamanho** (pequeno, médio ou grande)
3. Escolha a **posição** (esquerda, centro ou direita)
4. Veja a logo aparecer no preview com as configurações aplicadas

### Salvar Alterações:
1. Faça suas mudanças
2. Clique em **"Salvar Alterações"**
3. As configurações serão aplicadas em toda a plataforma

---

## 🔧 Recursos Adicionais

### Botões de Controle:
- **👁️ Pré-visualizar**: Atualiza o preview (automático ao mudar cores)
- **↻ Resetar**: Volta para as configurações salvas
- **💾 Salvar Alterações**: Salva todas as personalizações

### Sugestões de Paleta:
- Após fazer upload da logo, você verá **sugestões de paletas** baseadas nas cores da imagem
- Clique em uma paleta sugerida para aplicar automaticamente

---

## 📊 Estrutura do Banco de Dados

As seguintes colunas foram adicionadas à tabela `companies`:

| Coluna | Tipo | Padrão | Descrição |
|--------|------|--------|-----------|
| `background_color` | TEXT | #ffffff | Cor de fundo principal |
| `sidebar_background` | TEXT | #1a1a1a | Cor de fundo da sidebar |
| `sidebar_text` | TEXT | #ffffff | Cor do texto da sidebar |
| `button_color` | TEXT | #9b87f5 | Cor de fundo dos botões |
| `button_text_color` | TEXT | #ffffff | Cor do texto dos botões |
| `text_color` | TEXT | #000000 | Cor do texto geral |
| `heading_color` | TEXT | #1a1a1a | Cor dos títulos |
| `selected_item_color` | TEXT | #9b87f5 | Cor de itens selecionados |
| `logo_size` | TEXT | medium | Tamanho da logo |
| `logo_position` | TEXT | left | Posicionamento da logo |

---

## 🎯 Dicas de Uso

1. **Contraste**: Certifique-se de que as cores de texto têm bom contraste com o fundo
2. **Consistência**: Use cores que combinem com a identidade visual da empresa
3. **Teste**: Sempre use o preview para verificar antes de salvar
4. **Logo**: Use logos em formato PNG com fundo transparente para melhor resultado
5. **Acessibilidade**: Evite combinações de cores que dificultem a leitura

---

## ❓ Solução de Problemas

**As cores não aparecem no preview?**
- Verifique se você executou o SQL no Supabase
- Recarregue a página após executar o SQL

**A logo não aparece?**
- Verifique se o formato é PNG, JPG ou SVG
- Certifique-se de que o arquivo tem menos de 5MB

**Não consigo salvar?**
- Verifique se as credenciais do Supabase estão configuradas
- Veja o console do navegador (F12) para erros

---

## 🚀 Próximos Passos

Após personalizar, as cores serão aplicadas automaticamente em:
- Dashboard do administrador
- Portal dos revendedores
- Área de checkout dos clientes
- Todos os componentes da plataforma

---

**Desenvolvido com ❤️ para UP Vendas**
