# UP Vendas Clone

### Overview
This project is a clone of UP Vendas, a fintech platform for direct sales management. It automates payment splitting and multi-level commission distribution for resellers. The platform offers financial management, branding customization, and order tracking, supporting a multi-tenant architecture with hierarchical levels for administration, company management, reseller operations, and end-customer interactions.

### User Preferences
I prefer clear and concise explanations. When making changes, please outline the proposed modifications and their impact before proceeding. I value iterative development and detailed explanations for complex features. Do not make changes to files related to `changelogs`, `update logs`, or `date-wise entries`.

### System Architecture
The system utilizes a modern web stack:
- **Frontend**: React, TypeScript, and Vite, with UI components styled using `shadcn-ui` and Tailwind CSS. React Query manages data fetching.
- **Backend**: Supabase, leveraging PostgreSQL for the database and Edge Functions for serverless logic.
- **Multi-tenancy**: Features four hierarchical levels: Platform (Admin Master), Company/Brand, Reseller/Consultant, and End Customer, ensuring segregated data and customizable experiences.
- **UI/UX**: Provides dynamic branding capabilities, allowing companies to customize `accent_color`, `color_palette`, and upload logos, with automatic color extraction from logos. Includes comprehensive admin and reseller dashboards for product management, sales tracking, and financial oversight.
- **Key Features**:
    - Automated multi-level commission calculation and distribution with dynamic tiers.
    - Payment link generation for resellers.
    - Financial management and withdrawal processing.
    - Real-time stock updates, order tracking, and sales (POS) system supporting various payment methods (PIX, Card, Cash).
    - Store builder interface for resellers with drag-and-drop customization and enhanced product filtering.
    - Realtime synchronization: Branding changes made by an admin are automatically reflected in the reseller platform via Supabase Realtime subscriptions.

### External Dependencies
- **Supabase**: Used for PostgreSQL database and Edge Functions. Requires:
  - `VITE_SUPABASE_URL` - Your Supabase project URL
  - `VITE_SUPABASE_PUBLISHABLE_KEY` - Your Supabase anon/public key
  - Note: If not configured, the app runs with a stub client (limited functionality)
- **Stripe**: Integrated for payment processing and automated payment splitting. Requires:
  - `STRIPE_SECRET_KEY` - Your Stripe secret key (sk_test_* or sk_live_*)
  - `STRIPE_PUBLISHABLE_KEY` - Your Stripe publishable key (pk_test_* or pk_live_*)
- **shadcn-ui**: Component library for UI development.
- **React Query**: For data fetching, caching, and state management.
- **Vite**: Build tool and development server.
- **npm**: Package manager.

### Stripe Integration (November 26, 2025)
The Stripe integration uses environment secrets for easy customization:
- **Credentials**: Uses `STRIPE_SECRET_KEY` and `STRIPE_PUBLISHABLE_KEY` secrets
  - When ready to switch to your own fintech, just update these keys
- **Architecture**:
  - Express server (`server/index.ts`) runs on localhost:3001 and handles all payment API calls
  - Vite proxy forwards `/api/*` requests to the Express server
  - Both servers run concurrently via `npm run dev` (using concurrently package)
- **API Endpoints**:
  - `POST /api/payments/create-intent` - Creates Stripe Payment Intent for PIX and Card
  - `POST /api/payments/webhook` - Handles Stripe webhooks (signature verification enabled)
  - `GET /api/stripe/publishable-key` - Returns publishable key from secrets
- **Frontend Services**:
  - `PaymentService.ts` - Creates sales and initiates payment flows via local API
  - `StripeService.ts` - Loads Stripe.js and handles card confirmations
- **Payment Methods Supported**:
  - **Card**: Creates Payment Intent, redirects to card payment page with Stripe Elements
  - **PIX**: Creates Payment Intent with PIX QR code, displays QR code for scanning
  - **Cash**: Direct sale confirmation without Stripe (manual payment)
- **Packages**: `stripe`, `express`, `tsx`, `concurrently`
- **Status**: Ready for payment processing

### Replit Environment Setup (November 26, 2025)
The project has been successfully imported and configured for the Replit environment:
- **Development Environment**:
  - Frontend: Vite dev server on `0.0.0.0:5000` (webview)
  - Backend: Express server on `localhost:3001` (internal, proxied via Vite)
  - Workflow: `npm run dev` runs both servers concurrently
  - Vite configured with `allowedHosts: true` for proper Replit proxy support
  - Vite proxy forwards `/api/*` requests to Express server on port 3001
- **Environment Variables Configured** ✅:
  - `STRIPE_SECRET_KEY` - Stripe secret key ✅ Connected
  - `STRIPE_PUBLISHABLE_KEY` - Stripe publishable key ✅ Connected
  - `VITE_SUPABASE_URL` - Supabase project URL ✅ Connected
  - `VITE_SUPABASE_PUBLISHABLE_KEY` - Supabase anon/public key ✅ Connected
- **Deployment Configuration**:
  - Type: Autoscale (stateless web app)
  - Build: `npm run build`
  - Run: Backend + Vite preview on port 5000
- **Git Configuration**: `.gitignore` created for Node.js project
- **Dependencies**: All npm packages installed successfully
- **Status**: ✅ Fully operational with all integrations connected

### Dynamic Commission System (November 26, 2025)
The commission configuration system now fully connects admin settings to the payment flow:
- **Admin Configuration Page** (`/admin/commission-config`):
  - Toggle to enable/disable dynamic tiers
  - Configurable tiers with min/max sales thresholds and percentage splits
  - Real-time sync to Supabase `commission_config` table
- **Frontend Integration** (`useCommissionConfig` hook):
  - Fetches commission config from Supabase with real-time updates
  - Calculates reseller's monthly sales volume from `sales_with_split` table
  - Determines correct tier based on volume and returns appropriate percentages
  - Realtime subscription updates the UI automatically when admin changes config
- **SellProductModal Integration**:
  - Displays dynamic commission percentages (not hardcoded 70/30)
  - Shows tier name badge when dynamic tiers are enabled
  - Shows reseller's current tier and monthly sales volume
- **Server-side Processing** (`server/index.ts`):
  - Fetches commission config from Supabase for each payment
  - Calculates correct tier based on reseller's monthly volume
  - Applies tier-specific split to Stripe payment metadata
- **Flow**: Admin changes tier -> Supabase updated -> Realtime subscription triggers UI update -> Next payment uses new percentages

### Supabase Connection (November 26, 2025)
Successfully connected to Supabase with the following configuration:
- **URL**: Configured via `VITE_SUPABASE_URL` secret
- **Anon Key**: Configured via `VITE_SUPABASE_PUBLISHABLE_KEY` secret
- **Features Working**:
  - Products table (products displayed in store and admin)
  - Companies table (branding configuration)
  - Resellers table (reseller management)
  - Sales with Split table (payment tracking)
  - Commission configuration (dynamic tiers with real-time updates)
  - Realtime subscriptions (branding and commission updates)
- **Tables Required**:
  - `products` - Product catalog with stock management
  - `companies` - Company/brand configuration and branding
  - `resellers` - Reseller accounts
  - `sales_with_split` - Sales with automatic commission split
  - `commission_config` - Commission tier configuration
  - `stock_movements` - Inventory ledger for idempotent stock updates
  - `reseller_stores` - Reseller store configurations (product selection)

### Reseller Store Configuration (November 26, 2025)
Store configurations are now persisted to Supabase instead of localStorage:
- **Table**: `reseller_stores` with columns:
  - `id` (UUID primary key)
  - `reseller_id` (UUID, unique constraint)
  - `product_ids` (UUID array - selected products)
  - `created_at`, `updated_at` timestamps
- **RLS Policies**: Resellers can only access their own store configuration
- **Implementation** (`Store.tsx`):
  - Loads configuration from Supabase on page load
  - Saves via upsert when reseller adds/removes products
  - Graceful fallback to empty store if table not available
- **SQL Setup**: See `SETUP_RESELLER_STORES.sql` for table creation and policies

### Sales Page & Stock Management (November 26, 2025)
The Sales page now displays complete transaction history with automatic stock management:
- **Sales Page** (`/reseller/sales`):
  - Displays all sales with product name, reference, and image
  - Shows payment method (PIX, Cartão, Dinheiro) with icons
  - Displays total value and reseller commission with percentage
  - Real-time status updates via Supabase subscriptions
  - Summary cards: Total Sales, Total Received, Pending Payments
  - Filters by status (all, pending, confirmed) and date range
- **Stock Decrement on Payment Confirmation**:
  - `POST /api/payments/confirm` endpoint confirms payment and decreases stock
  - Webhook handler (`payment_intent.succeeded`) also decreases stock
  - Works for all payment methods (Card, PIX, Cash)
  - Stock is decremented by 1 for each confirmed sale
- **Integration Flow**:
  - Card: Payment confirmed → `/api/payments/confirm` called → stock decreased
  - PIX: Stripe webhook → stock decreased in webhook handler
  - Cash: Sale created → immediate confirmation → stock decreased

### Financial System & Withdrawals (November 26, 2025)
Complete financial management system for reseller withdrawals:
- **Financial Dashboard** (`/reseller/financial`):
  - **Saldo Disponível**: Balance available for immediate withdrawal
  - **A Liberar**: Funds pending release based on payment method
  - **Aguardando Pagamento**: Unpaid sales (pending customer payment)
  - **Total Ganho**: Total commissions earned
  - Shows "Valores a Liberar" with release dates for each pending transaction
- **Payment Release Rules** (based on Brazilian fintech standards):
  - **PIX**: D+1 (available 1 day after payment confirmation)
  - **Cartão (Card)**: D+30 (available 30 days after payment confirmation)
  - **Dinheiro (Cash)**: D+0 (available immediately)
- **Bank Account Management**:
  - Add/edit multiple bank accounts with Brazilian banks list
  - Supports PIX keys (CPF, CNPJ, email, phone, random)
  - Set primary account for withdrawals
- **Withdrawal Requests**:
  - Request withdrawals from available balance
  - Minimum withdrawal: R$ 20,00
  - Transfer types: PIX (instant) or TED (1 business day)
  - Track withdrawal status (solicitado, em_processamento, concluido, cancelado)
- **Database Tables Required** (run `SETUP_FINANCIAL_SYSTEM.sql` in Supabase):
  - `bank_accounts` - Stores reseller bank details
  - `withdrawals` - Tracks withdrawal requests and status
- **React Hooks**:
  - `useFinancialSummary` - Calculates balance summary with release dates
  - `useBankAccounts` - CRUD operations for bank accounts
  - `useWithdrawals` - Withdrawal request management
- **Components**:
  - `BalanceCard` - Displays balance metrics with tooltips
  - `FutureBalanceList` - Shows pending releases with dates
  - `BankAccountForm` - Modal for adding/editing bank accounts
  - `WithdrawalModal` - Modal for requesting withdrawals
- **Status**: Fully implemented; requires Supabase table setup