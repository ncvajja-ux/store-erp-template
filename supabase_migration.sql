-- ============================================================
--  Fat Closet CRM — Supabase Migration
--  Converts all 6 SQLite DBs into a single Postgres schema
--  Run this in Supabase SQL Editor (Table Editor → SQL)
-- ============================================================

-- ────────────────────────────────────────────────────────────
--  1. CUSTOMERS  (was customers.db → kna1)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS kna1 (
    kunnr       TEXT PRIMARY KEY CHECK (char_length(kunnr) = 6),
    name        TEXT NOT NULL,
    number      TEXT,
    address     TEXT,
    email       TEXT,
    gstin       TEXT,
    dob         TEXT,
    anniversary TEXT,
    notes       TEXT,
    status      TEXT NOT NULL DEFAULT 'Active',
    created_at  TIMESTAMPTZ DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
--  2. BUYERS  (was buyers.db → buyers)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS buyers (
    buyer_id     TEXT PRIMARY KEY CHECK (char_length(buyer_id) = 6),
    name         TEXT NOT NULL,
    phone        TEXT,
    email        TEXT,
    gstin        TEXT,
    tax_id       TEXT,
    export_id    TEXT,
    addr1        TEXT,
    addr2        TEXT,
    city         TEXT,
    state        TEXT,
    country      TEXT NOT NULL DEFAULT 'India',
    zip          TEXT,
    ship_city    TEXT,
    payment_terms TEXT,
    status       TEXT NOT NULL DEFAULT 'Active',
    created_at   TIMESTAMPTZ DEFAULT NOW()
);

-- ────────────────────────────────────────────────────────────
--  3. INVENTORY  (was inventory.db)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS mara (
    matnr          TEXT PRIMARY KEY CHECK (char_length(matnr) = 6),
    brand          TEXT,
    brandfamily    TEXT,
    size           TEXT,
    quantity       INTEGER NOT NULL DEFAULT 0,
    price          NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    cost_price     NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    mrp            NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    reserved       INTEGER NOT NULL DEFAULT 0,
    gender         TEXT,
    category       TEXT,
    subcategory    TEXT,
    subsubcategory TEXT,
    color          TEXT,
    fit            TEXT,
    tax_category   TEXT,
    material_type  TEXT,
    image_data     TEXT,
    param1         TEXT,
    param2         TEXT
);

CREATE TABLE IF NOT EXISTS categories (
    id          SERIAL PRIMARY KEY,
    category    TEXT NOT NULL,
    subcategory TEXT NOT NULL,
    UNIQUE (category, subcategory)
);

CREATE TABLE IF NOT EXISTS category_l3 (
    id             SERIAL PRIMARY KEY,
    category       TEXT NOT NULL,
    subcategory    TEXT NOT NULL,
    subsubcategory TEXT NOT NULL,
    sizes          TEXT,
    UNIQUE (category, subcategory, subsubcategory)
);

CREATE TABLE IF NOT EXISTS brands (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS colors (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE,
    hex  TEXT
);

CREATE TABLE IF NOT EXISTS fits (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS material_types (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

-- ────────────────────────────────────────────────────────────
--  4. TRANSACTIONS  (was transactions.db)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS vbak (
    order_id              TEXT PRIMARY KEY,
    kunnr                 TEXT NOT NULL,
    status                TEXT NOT NULL DEFAULT 'TEMP',
    payment_status        TEXT NOT NULL DEFAULT 'PENDING',
    paid_amount           NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    customer_discount_pct NUMERIC(5,2)  NOT NULL DEFAULT 0.00,
    order_type            TEXT NOT NULL DEFAULT 'S',   -- 'S' = Sale, 'R' = Return
    original_order_id     TEXT,
    return_reason         TEXT,
    created_at            TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS vbap (
    order_id     TEXT NOT NULL,
    matnr        TEXT NOT NULL,
    quantity     INTEGER       NOT NULL DEFAULT 1,
    price        NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    mrp          NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    discount_pct NUMERIC(5,2)  NOT NULL DEFAULT 0.00,
    gst_rate     NUMERIC(5,2)  NOT NULL DEFAULT 0.00,
    line_total   NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    PRIMARY KEY (order_id, matnr)
);

CREATE TABLE IF NOT EXISTS return_reasons (
    id         SERIAL PRIMARY KEY,
    reason     TEXT NOT NULL UNIQUE,
    active     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS po_header (
    po_id           TEXT PRIMARY KEY,
    buyer_id        TEXT NOT NULL,
    po_date         DATE DEFAULT CURRENT_DATE,
    payment_terms   TEXT,
    payment_status  TEXT NOT NULL DEFAULT 'PENDING',
    receiver_name   TEXT,
    receiver_phone  TEXT,
    receiver_email  TEXT,
    receiver_gstin  TEXT,
    tax_id          TEXT,
    export_id       TEXT,
    addr1           TEXT,
    addr2           TEXT,
    city            TEXT,
    state           TEXT,
    country         TEXT NOT NULL DEFAULT 'India',
    zip             TEXT,
    ship_city       TEXT,
    notes           TEXT,
    created_at      TIMESTAMPTZ DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS po_items (
    po_id      TEXT    NOT NULL,
    line_no    INTEGER NOT NULL,
    matnr      TEXT    NOT NULL,
    quantity   INTEGER       NOT NULL DEFAULT 1,
    unit_price NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    line_total NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    status     TEXT    NOT NULL DEFAULT 'Created',
    PRIMARY KEY (po_id, line_no)
);

-- ────────────────────────────────────────────────────────────
--  5. PRICING  (was pricing.db)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS gst_config (
    id           SERIAL PRIMARY KEY,
    tax_category TEXT NOT NULL UNIQUE,
    gst_rate     NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    valid_from   DATE NOT NULL DEFAULT CURRENT_DATE,
    valid_to     TEXT NOT NULL DEFAULT '12319999'
);

CREATE TABLE IF NOT EXISTS sales_price (
    id         SERIAL PRIMARY KEY,
    matnr      TEXT          NOT NULL,
    valid_from DATE          NOT NULL,
    valid_to   TEXT,
    unit_price NUMERIC(12,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE IF NOT EXISTS customer_discount (
    id           SERIAL PRIMARY KEY,
    kunnr        TEXT         NOT NULL,
    discount_pct NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    valid_from   DATE         NOT NULL,
    valid_to     TEXT
);

CREATE TABLE IF NOT EXISTS product_discount (
    id           SERIAL PRIMARY KEY,
    matnr        TEXT         NOT NULL,
    discount_pct NUMERIC(5,2) NOT NULL DEFAULT 0.00,
    valid_from   DATE         NOT NULL,
    valid_to     TEXT
);

-- ────────────────────────────────────────────────────────────
--  6. HR  (was hr.db)
-- ────────────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS departments (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS designations (
    id   SERIAL PRIMARY KEY,
    name TEXT NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS employees (
    emp_id      TEXT PRIMARY KEY,
    name        TEXT NOT NULL,
    pan         TEXT,
    aadhar      TEXT,
    salary      NUMERIC(12,2) NOT NULL DEFAULT 0.00,
    start_date  DATE,
    end_date    DATE,
    pay_mode    TEXT    NOT NULL DEFAULT 'cash',
    salary_day  INTEGER,
    department  TEXT,
    designation TEXT,
    phone       TEXT,
    address     TEXT,
    status      TEXT    NOT NULL DEFAULT 'active'
);

CREATE TABLE IF NOT EXISTS salary_headers (
    header_id  TEXT PRIMARY KEY,
    emp_id     TEXT NOT NULL,
    month      TEXT NOT NULL,           -- format: YYYY-MM
    total_paid NUMERIC(12,2) DEFAULT 0.00,
    notes      TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE (emp_id, month)
);

CREATE TABLE IF NOT EXISTS salary_lines (
    line_id      TEXT PRIMARY KEY,
    header_id    TEXT NOT NULL,
    payment_type TEXT NOT NULL,
    amount       NUMERIC(12,2) NOT NULL,
    pay_date     DATE          NOT NULL,
    pay_mode     TEXT          NOT NULL,
    notes        TEXT
);

CREATE TABLE IF NOT EXISTS attendance (
    att_id   TEXT PRIMARY KEY,
    emp_id   TEXT NOT NULL,
    att_date DATE NOT NULL,
    status   TEXT NOT NULL,
    notes    TEXT,
    UNIQUE (emp_id, att_date)
);

-- ────────────────────────────────────────────────────────────
--  SEED DATA
-- ────────────────────────────────────────────────────────────
-- Categories
INSERT INTO categories (category, subcategory) VALUES
    ('Tops','Formal Shirts'),('Tops','Overshirts'),('Tops','Jackets'),
    ('Tops','T-Shirts - Round Neck'),('Tops','T-Shirts - Collar'),('Tops','Active Wear'),
    ('Bottom','Denims'),('Bottom','Chino'),('Bottom','Cargo'),('Bottom','Formal'),
    ('Bottom','Tracks'),('Bottom','Shorts'),('Bottom','Sleep Wear'),
    ('Bottom','Inner Wear'),('Bottom','Leisure'),
    ('Footwear','Running'),('Footwear','Sneakers'),('Footwear','Loafers'),
    ('Footwear','Formal'),('Footwear','Casual'),
    ('Accessories','Bags'),('Accessories','Wallets'),('Accessories','Perfumes'),
    ('Accessories','Cosmetics'),('Accessories','Belts'),('Accessories','Luggage')
ON CONFLICT DO NOTHING;

-- GST config
INSERT INTO gst_config (tax_category, gst_rate, valid_from) VALUES
    ('Apparel',      5.00, CURRENT_DATE),
    ('Footwear',    12.00, CURRENT_DATE),
    ('Accessories', 18.00, CURRENT_DATE),
    ('Innerwear',    5.00, CURRENT_DATE),
    ('Sportswear',  12.00, CURRENT_DATE)
ON CONFLICT DO NOTHING;

-- Return reasons
INSERT INTO return_reasons (reason) VALUES
    ('Defective Product'),
    ('Wrong Size'),
    ('Wrong Product Delivered'),
    ('Customer Changed Mind'),
    ('Damaged in Transit'),
    ('Quality Not as Expected'),
    ('Duplicate Order')
ON CONFLICT DO NOTHING;

-- ────────────────────────────────────────────────────────────
--  INDEXES  (for common query patterns)
-- ────────────────────────────────────────────────────────────
CREATE INDEX IF NOT EXISTS idx_vbak_kunnr        ON vbak (kunnr);
CREATE INDEX IF NOT EXISTS idx_vbak_order_type   ON vbak (order_type);
CREATE INDEX IF NOT EXISTS idx_vbak_created_at   ON vbak (created_at);
CREATE INDEX IF NOT EXISTS idx_vbap_order_id     ON vbap (order_id);
CREATE INDEX IF NOT EXISTS idx_vbap_matnr        ON vbap (matnr);
CREATE INDEX IF NOT EXISTS idx_sales_price_matnr ON sales_price (matnr);
CREATE INDEX IF NOT EXISTS idx_prod_disc_matnr   ON product_discount (matnr);
CREATE INDEX IF NOT EXISTS idx_cust_disc_kunnr   ON customer_discount (kunnr);
CREATE INDEX IF NOT EXISTS idx_po_items_po_id    ON po_items (po_id);
CREATE INDEX IF NOT EXISTS idx_employees_status  ON employees (status);
CREATE INDEX IF NOT EXISTS idx_attendance_emp    ON attendance (emp_id, att_date);
CREATE INDEX IF NOT EXISTS idx_salary_lines_hdr  ON salary_lines (header_id);
