-- Script para permitir acesso público à tabela companies (DEMO/DESENVOLVIMENTO)
-- ATENÇÃO: Isso remove a segurança! Use apenas para testes/demonstração

-- Opção 1: Desabilitar RLS completamente (mais simples para testes)
ALTER TABLE companies DISABLE ROW LEVEL SECURITY;

-- OU Opção 2: Manter RLS mas permitir acesso público (mais seguro)
-- Comente a linha acima e descomente as linhas abaixo se preferir:

-- DROP POLICY IF EXISTS "Enable read access for all users" ON companies;
-- DROP POLICY IF EXISTS "Enable insert access for all users" ON companies;
-- DROP POLICY IF EXISTS "Enable update access for all users" ON companies;

-- CREATE POLICY "Enable read access for all users" 
--   ON companies FOR SELECT 
--   USING (true);

-- CREATE POLICY "Enable insert access for all users" 
--   ON companies FOR INSERT 
--   WITH CHECK (true);

-- CREATE POLICY "Enable update access for all users" 
--   ON companies FOR UPDATE 
--   USING (true)
--   WITH CHECK (true);

-- Verificar se funcionou
SELECT * FROM companies LIMIT 1;
