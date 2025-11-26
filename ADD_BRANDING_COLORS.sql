-- Script SQL para adicionar novos campos de personalização à tabela companies
-- Execute este script no Supabase SQL Editor

-- Adicionar novos campos de cores e configuração de logo à tabela companies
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

-- Comentários explicativos para cada campo
COMMENT ON COLUMN companies.background_color IS 'Cor de fundo principal da aplicação';
COMMENT ON COLUMN companies.sidebar_background IS 'Cor de fundo da barra lateral/menu';
COMMENT ON COLUMN companies.sidebar_text IS 'Cor do texto na barra lateral';
COMMENT ON COLUMN companies.button_color IS 'Cor de fundo dos botões principais';
COMMENT ON COLUMN companies.button_text_color IS 'Cor do texto dos botões';
COMMENT ON COLUMN companies.text_color IS 'Cor do texto geral da aplicação';
COMMENT ON COLUMN companies.heading_color IS 'Cor dos títulos e cabeçalhos';
COMMENT ON COLUMN companies.selected_item_color IS 'Cor de itens selecionados no menu';
COMMENT ON COLUMN companies.logo_size IS 'Tamanho da logo (small, medium, large)';
COMMENT ON COLUMN companies.logo_position IS 'Posicionamento da logo (left, center, right)';

-- Opcional: Atualizar a empresa existente com valores padrão (se houver)
-- Descomente a linha abaixo se quiser aplicar valores padrão à empresa existente
-- UPDATE companies SET 
--   background_color = COALESCE(background_color, '#ffffff'),
--   sidebar_background = COALESCE(sidebar_background, '#1a1a1a'),
--   sidebar_text = COALESCE(sidebar_text, '#ffffff'),
--   button_color = COALESCE(button_color, '#9b87f5'),
--   button_text_color = COALESCE(button_text_color, '#ffffff'),
--   text_color = COALESCE(text_color, '#000000'),
--   heading_color = COALESCE(heading_color, '#1a1a1a'),
--   selected_item_color = COALESCE(selected_item_color, '#9b87f5'),
--   logo_size = COALESCE(logo_size, 'medium'),
--   logo_position = COALESCE(logo_position, 'left')
-- WHERE id IS NOT NULL;
