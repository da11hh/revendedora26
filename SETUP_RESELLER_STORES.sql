-- Tabela para armazenar a configuração de loja de cada revendedora
-- Execute este SQL no Supabase SQL Editor

CREATE TABLE IF NOT EXISTS reseller_stores (
  id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
  reseller_id UUID NOT NULL REFERENCES resellers(id) ON DELETE CASCADE,
  product_ids UUID[] NOT NULL DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(reseller_id)
);

CREATE INDEX IF NOT EXISTS idx_reseller_stores_reseller_id ON reseller_stores(reseller_id);

ALTER TABLE reseller_stores ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow public access to reseller_stores"
ON reseller_stores FOR ALL
TO public
USING (true)
WITH CHECK (true);

CREATE OR REPLACE FUNCTION update_reseller_stores_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS trigger_update_reseller_stores_updated_at ON reseller_stores;

CREATE TRIGGER trigger_update_reseller_stores_updated_at
BEFORE UPDATE ON reseller_stores
FOR EACH ROW
EXECUTE FUNCTION update_reseller_stores_updated_at();
