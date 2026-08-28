# Store ERP — Template

A full-featured retail store management system built with **React 18 + Vite** on the frontend and **Supabase** as the backend. Includes inventory, sales, customers, purchasing, wishlist, analytics, and more — ready to customise for your own store.

---

## Features

| Module | What it does |
|---|---|
| **Inventory** | SKU management, multi-image gallery (Cloudinary), stock tracking |
| **Sales** | Order creation, returns, sales pricing, customer discounts |
| **Customers** | CRM with groups, body types, purchase history, conflict alerts |
| **Purchase Orders** | PO creation, GRN, stock receipts from suppliers (buyers) |
| **Wishlist** | Customer wishlist with brand/product alerts |
| **Analytics** | Revenue, stock, product-match, and customer insights |
| **Config** | Schema migration, data management |
| **HR** | Basic staff records |
| **Lock Screen** | Supabase Auth login — email + password |

**Tech stack:** React 18 · Vite · Supabase (Postgres + Auth + RLS) · Cloudinary (image uploads) · Vercel (hosting)

---

## Quick Start

### 1. Prerequisites

- Node.js 18+
- A [Supabase](https://supabase.com) project (free tier works)
- A [Cloudinary](https://cloudinary.com) account with an **unsigned upload preset** (free tier works)

### 2. Clone and install

```bash
git clone https://github.com/YOUR_USERNAME/YOUR_REPO.git
cd YOUR_REPO
cd client && npm install
```

### 3. Configure environment

```bash
cp client/.env.example client/.env
```

Edit `client/.env` and fill in your Supabase and Cloudinary values.

### 4. Run the Supabase SQL

In your Supabase project → **SQL Editor**, run `supabase_schema.sql` to create all schemas, tables, indexes, RLS policies, and grants.

### 5. Create a login user

In your Supabase dashboard → **Authentication → Users → Add user**, create an account. This is what you'll use to log in to the app.

### 6. Start the dev server

```bash
cd client && npm run dev
```

Open [http://localhost:5173](http://localhost:5173).

---

## Deploy to Vercel

```bash
vercel
```

Add your environment variables in the Vercel dashboard under **Settings → Environment Variables** (same keys as `client/.env.example`).

---

## Project Structure

```
├── client/
│   ├── src/
│   │   ├── components/     # Shared UI — ERPLayout, Sidebar, StatsStrip, Toast, etc.
│   │   ├── lib/
│   │   │   ├── supabase.js # Supabase client + schema helpers
│   │   │   └── imagekit.js # Cloudinary upload + URL transform helpers
│   │   ├── pages/          # One file per module
│   │   └── App.jsx         # Auth gate + routing
│   ├── .env.example
│   └── vite.config.js
├── supabase_schema.sql     # Full DB schema — run once in SQL Editor
├── vercel.json             # SPA rewrite config for Vercel
└── README.md
```

---

## Customising

- **Branding:** search for `"Fat Closet"` across `client/src/` and replace with your store name
- **Sidebar modules:** edit `client/src/components/Sidebar.jsx`
- **Schemas:** add new Supabase schemas and expose them in `client/src/lib/supabase.js`
- **Image storage:** `client/src/lib/imagekit.js` — swap Cloudinary for any provider by rewriting `uploadToImageKit()`

---

## Database

All tables live in named Supabase schemas (not `public`):

| Schema | Tables |
|---|---|
| `inventory` | `products`, `variants`, `product_images` |
| `customers` | `kna1`, `groups`, `group_members` |
| `transactions` | `vbak` (orders), `vbap` (lines), `return_reasons` |
| `pricing` | `sales_prices`, `customer_discounts`, `product_discounts` |
| `buyers` | `buyers`, `lfa1` (supplier master) |
| `hr` | `staff` |

Every table has RLS enabled with an `authenticated` + `anon` full-access policy (tighten as needed).

---

## License

MIT
