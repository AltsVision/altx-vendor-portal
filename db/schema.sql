-- (same as v0.2 from earlier)
CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";
CREATE EXTENSION IF NOT EXISTS citext;
CREATE TABLE organizations (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), name text NOT NULL, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE users (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, email citext UNIQUE NOT NULL, full_name text NOT NULL, is_external boolean NOT NULL DEFAULT false, vendor_id uuid, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE roles (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, code text NOT NULL, UNIQUE(org_id, code));
CREATE TABLE user_roles (user_id uuid NOT NULL REFERENCES users(id) ON DELETE CASCADE, role_id uuid NOT NULL REFERENCES roles(id) ON DELETE CASCADE, PRIMARY KEY(user_id, role_id));
CREATE TABLE funds (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, name text NOT NULL, currency char(3) NOT NULL DEFAULT 'USD', created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(org_id, name));
CREATE TABLE deals (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, fund_id uuid NOT NULL REFERENCES funds(id) ON DELETE RESTRICT, name text NOT NULL, status text NOT NULL DEFAULT 'Active', currency char(3) NOT NULL DEFAULT 'USD', created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(org_id, name));
CREATE TABLE vendors (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, legal_name text NOT NULL, dba_name text, tax_country char(2), risk_tier text NOT NULL DEFAULT 'Standard', status text NOT NULL DEFAULT 'Pending', created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(org_id, legal_name));
CREATE TABLE vendor_documents (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE, doc_type text NOT NULL, file_key text NOT NULL, uploaded_at timestamptz NOT NULL DEFAULT now(), valid_until date, status text NOT NULL DEFAULT 'Submitted');
CREATE TABLE vendor_bank_accounts (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE CASCADE, account_nick text NOT NULL, currency char(3) NOT NULL DEFAULT 'USD', bank_name text, account_encrypted bytea, routing_encrypted bytea, is_default boolean NOT NULL DEFAULT true, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE purchase_orders (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, deal_id uuid NOT NULL REFERENCES deals(id) ON DELETE RESTRICT, vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE RESTRICT, po_number text NOT NULL, currency char(3) NOT NULL DEFAULT 'USD', total_amount numeric(18,4) NOT NULL, tolerance_bps integer NOT NULL DEFAULT 50, status text NOT NULL DEFAULT 'Open', issued_at timestamptz NOT NULL DEFAULT now(), UNIQUE(org_id, po_number));
CREATE TABLE po_lines (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), po_id uuid NOT NULL REFERENCES purchase_orders(id) ON DELETE CASCADE, category text NOT NULL, description text, qty numeric(18,4) NOT NULL DEFAULT 1, unit_price numeric(18,4) NOT NULL DEFAULT 0, line_total numeric(18,4) GENERATED ALWAYS AS (qty * unit_price) STORED);
CREATE TABLE budget_ledger (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, deal_id uuid NOT NULL REFERENCES deals(id) ON DELETE CASCADE, category text NOT NULL, entry_type text NOT NULL, amount numeric(18,4) NOT NULL, currency char(3) NOT NULL DEFAULT 'USD', ref_table text, ref_id uuid, created_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE invoices (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, vendor_id uuid NOT NULL REFERENCES vendors(id) ON DELETE RESTRICT, invoice_number text NOT NULL, invoice_date date NOT NULL, currency char(3) NOT NULL DEFAULT 'USD', amount_total numeric(18,4) NOT NULL, status text NOT NULL DEFAULT 'Draft', created_by uuid, created_at timestamptz NOT NULL DEFAULT now(), UNIQUE(org_id, vendor_id, invoice_number));
CREATE TABLE invoice_allocations (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), invoice_id uuid NOT NULL REFERENCES invoices(id) ON DELETE CASCADE, po_line_id uuid NOT NULL REFERENCES po_lines(id) ON DELETE RESTRICT, amount numeric(18,4) NOT NULL);
CREATE TABLE approvals (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, subject_type text NOT NULL, subject_id uuid NOT NULL, step integer NOT NULL, approver_id uuid NOT NULL, decision text, decided_at timestamptz, comment text);
CREATE TABLE attachments (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, subject_type text NOT NULL, subject_id uuid NOT NULL, file_key text NOT NULL, file_name text NOT NULL, uploaded_by uuid, uploaded_at timestamptz NOT NULL DEFAULT now());
CREATE TABLE audit_events (id uuid PRIMARY KEY DEFAULT gen_random_uuid(), org_id uuid NOT NULL REFERENCES organizations(id) ON DELETE CASCADE, actor_user_id uuid, action text NOT NULL, entity_type text NOT NULL, entity_id uuid NOT NULL, diff_json jsonb, created_at timestamptz NOT NULL DEFAULT now());
CREATE VIEW po_remaining AS
SELECT po.id AS po_id, po.po_number, po.total_amount, COALESCE(SUM(ia.amount), 0) AS invoiced_amount,
       (po.total_amount - COALESCE(SUM(ia.amount), 0)) AS remaining_amount
FROM purchase_orders po
LEFT JOIN po_lines pl ON pl.po_id = po.id
LEFT JOIN invoice_allocations ia ON ia.po_line_id = pl.id
GROUP BY po.id;
CREATE INDEX idx_deals_fund ON deals(fund_id);
CREATE INDEX idx_po_deal ON purchase_orders(deal_id);
CREATE INDEX idx_invoice_vendor ON invoices(vendor_id);
CREATE INDEX idx_alloc_invoice ON invoice_allocations(invoice_id);
CREATE INDEX idx_alloc_pol ON invoice_allocations(po_line_id);
