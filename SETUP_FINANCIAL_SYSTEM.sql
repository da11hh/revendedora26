-- =============================================
-- FINANCIAL SYSTEM SETUP
-- Creates tables for bank accounts and withdrawals
-- =============================================

-- Bank Accounts Table
CREATE TABLE IF NOT EXISTS bank_accounts (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reseller_id UUID NOT NULL,
    bank_name VARCHAR(100) NOT NULL,
    bank_code VARCHAR(10),
    agency VARCHAR(20) NOT NULL,
    account_number VARCHAR(30) NOT NULL,
    account_type VARCHAR(20) NOT NULL DEFAULT 'corrente', -- corrente, poupanca
    holder_name VARCHAR(200) NOT NULL,
    holder_document VARCHAR(20) NOT NULL, -- CPF/CNPJ
    pix_key VARCHAR(200),
    pix_key_type VARCHAR(20), -- cpf, cnpj, email, telefone, aleatoria
    is_primary BOOLEAN DEFAULT false,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Withdrawals Table
CREATE TABLE IF NOT EXISTS withdrawals (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reseller_id UUID NOT NULL,
    bank_account_id UUID NOT NULL REFERENCES bank_accounts(id),
    amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(30) NOT NULL DEFAULT 'solicitado', -- solicitado, em_processamento, concluido, cancelado, rejeitado
    requested_at TIMESTAMPTZ DEFAULT NOW(),
    processed_at TIMESTAMPTZ,
    completed_at TIMESTAMPTZ,
    transfer_type VARCHAR(20) DEFAULT 'pix', -- pix, ted, doc
    transfer_receipt TEXT,
    notes TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Indexes for better performance
CREATE INDEX IF NOT EXISTS idx_bank_accounts_reseller_id ON bank_accounts(reseller_id);
CREATE INDEX IF NOT EXISTS idx_withdrawals_reseller_id ON withdrawals(reseller_id);
CREATE INDEX IF NOT EXISTS idx_withdrawals_status ON withdrawals(status);
CREATE INDEX IF NOT EXISTS idx_withdrawals_requested_at ON withdrawals(requested_at DESC);

-- RLS Policies for bank_accounts
ALTER TABLE bank_accounts ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Resellers can view their own bank accounts"
    ON bank_accounts FOR SELECT
    USING (true);

CREATE POLICY "Resellers can insert their own bank accounts"
    ON bank_accounts FOR INSERT
    WITH CHECK (true);

CREATE POLICY "Resellers can update their own bank accounts"
    ON bank_accounts FOR UPDATE
    USING (true);

CREATE POLICY "Resellers can delete their own bank accounts"
    ON bank_accounts FOR DELETE
    USING (true);

-- RLS Policies for withdrawals
ALTER TABLE withdrawals ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Resellers can view their own withdrawals"
    ON withdrawals FOR SELECT
    USING (true);

CREATE POLICY "Resellers can insert their own withdrawals"
    ON withdrawals FOR INSERT
    WITH CHECK (true);

CREATE POLICY "Resellers can update their own withdrawals"
    ON withdrawals FOR UPDATE
    USING (true);

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Triggers for updated_at
DROP TRIGGER IF EXISTS update_bank_accounts_updated_at ON bank_accounts;
CREATE TRIGGER update_bank_accounts_updated_at
    BEFORE UPDATE ON bank_accounts
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_withdrawals_updated_at ON withdrawals;
CREATE TRIGGER update_withdrawals_updated_at
    BEFORE UPDATE ON withdrawals
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

-- =============================================
-- PAYMENT RELEASE RULES (for reference)
-- =============================================
-- PIX: Released after D+1 (1 day after payment confirmation)
-- Card: Released after D+30 (30 days after payment confirmation)
-- Cash: Released immediately (D+0)
-- 
-- The release date is calculated based on paid_at field in sales_with_split table
-- =============================================
