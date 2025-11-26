-- Script para corrigir a coluna user_id e permitir funcionamento sem autenticação

-- Opção 1: Tornar user_id NULLABLE (recomendado para demo/testes)
ALTER TABLE companies 
  ALTER COLUMN user_id DROP NOT NULL;

-- Opção 2: Criar um valor default para user_id
-- (descomente se preferir usar um UUID padrão em vez de NULL)
-- ALTER TABLE companies 
--   ALTER COLUMN user_id SET DEFAULT '00000000-0000-0000-0000-000000000000';

-- Verificar a estrutura da tabela
SELECT column_name, data_type, is_nullable, column_default
FROM information_schema.columns
WHERE table_name = 'companies'
AND column_name IN ('user_id', 'company_name', 'primary_color', 'secondary_color');

-- Tentar criar uma empresa de teste para verificar se funcionou
-- INSERT INTO companies (company_name, primary_color, secondary_color, accent_color)
-- VALUES ('Empresa Teste', '#9b87f5', '#7e69ab', '#d946ef')
-- RETURNING id, company_name, primary_color, secondary_color, accent_color;
