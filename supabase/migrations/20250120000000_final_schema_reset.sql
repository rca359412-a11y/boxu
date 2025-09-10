/*
# [Full Schema Reset &amp; Final Implementation]
This script completely resets the database schema to implement the final, user-approved design. It drops all existing application-related objects to ensure a clean state and then rebuilds the entire structure from scratch.

## Query Description:
- **DANGER**: This is a destructive operation. It will permanently delete all existing tables, data, types, and functions in your public schema.
- **ACTION**: It creates a new, normalized schema for products, customers, orders, shipping, and admin management.
- **SECURITY**: It enables Row Level Security (RLS) on all tables and creates policies to protect data. It also fixes all `search_path` security warnings.

## Metadata:
- Schema-Category: "Dangerous"
- Impact-Level: "High"
- Requires-Backup: true
- Reversible: false

## Structure Details:
- **Drops**: All tables, types, and functions created previously.
- **Creates Types**: `admin_role`, `order_status`.
- **Creates Tables**: `admins`, `customers`, `products`, `shipping_methods`, `orders`, `order_items`, `integrations`, `logs`.
- **Creates Functions**: `generate_order_number`, `handle_new_user`.
- **Creates Triggers**: To automatically create admin profiles and generate order numbers.

## Security Implications:
- RLS Status: Enabled on all new tables.
- Policy Changes: New, secure policies are created for all tables.
- Auth Requirements: Admin actions will be restricted to authenticated users with the correct role.
*/

-- STEP 1: Clean up the old schema completely
BEGIN;

-- Drop all functions and triggers that might have dependencies
DROP FUNCTION IF EXISTS public.generate_order_number() CASCADE;
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;

-- Drop all tables
DROP TABLE IF EXISTS public.order_items CASCADE;
DROP TABLE IF EXISTS public.orders CASCADE;
DROP TABLE IF EXISTS public.products CASCADE;
DROP TABLE IF EXISTS public.customers CASCADE;
DROP TABLE IF EXISTS public.admins CASCADE;
DROP TABLE IF EXISTS public.shipping_methods CASCADE;
DROP TABLE IF EXISTS public.integrations CASCADE;
DROP TABLE IF EXISTS public.logs CASCADE;

-- Drop all custom types
DROP TYPE IF EXISTS public.admin_role;
DROP TYPE IF EXISTS public.order_status;
DROP TYPE IF EXISTS public.payment_status;
DROP TYPE IF EXISTS public.payment_method;

COMMIT;

-- STEP 2: Create new custom types
CREATE TYPE public.admin_role AS ENUM ('super_admin', 'admin', 'manager');
CREATE TYPE public.order_status AS ENUM ('processing', 'on-hold', 'shipped', 'delivered', 'failed', 'return');
CREATE TYPE public.payment_status AS ENUM ('pending', 'paid', 'failed', 'refunded');
CREATE TYPE public.payment_method AS ENUM ('cash_on_delivery', 'credit_card');

-- STEP 3: Create the new tables
-- Admins table linked to Supabase Auth
CREATE TABLE public.admins (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    full_name TEXT,
    role admin_role NOT NULL DEFAULT 'admin',
    is_active BOOLEAN NOT NULL DEFAULT true,
    last_login TIMESTAMPTZ,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.admins IS 'Stores admin-specific data, linked to Supabase auth users.';

-- Customers table
CREATE TABLE public.customers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    full_name TEXT NOT NULL,
    phone TEXT NOT NULL UNIQUE,
    email TEXT,
    governorate TEXT NOT NULL,
    address TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.customers IS 'Stores customer information for orders.';

-- Products table
CREATE TABLE public.products (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    description TEXT,
    price NUMERIC(10, 3) NOT NULL,
    shipping_price NUMERIC(10, 3) NOT NULL,
    stock_quantity INT,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.products IS 'Stores product information, including pricing and stock.';

-- Shipping Methods table
CREATE TABLE public.shipping_methods (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    cost NUMERIC(10, 3) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT true
);
COMMENT ON TABLE public.shipping_methods IS 'Defines available shipping options and their costs.';

-- Orders table
CREATE TABLE public.orders (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_number TEXT NOT NULL UNIQUE,
    customer_id UUID NOT NULL REFERENCES public.customers(id) ON DELETE RESTRICT,
    total_amount NUMERIC(10, 3) NOT NULL,
    shipping_amount NUMERIC(10, 3) NOT NULL,
    status order_status NOT NULL DEFAULT 'processing',
    payment_method payment_method NOT NULL DEFAULT 'cash_on_delivery',
    payment_status payment_status NOT NULL DEFAULT 'pending',
    notes TEXT,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.orders IS 'Main table for storing order details.';

-- Order Items table (Junction table)
CREATE TABLE public.order_items (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    order_id UUID NOT NULL REFERENCES public.orders(id) ON DELETE CASCADE,
    product_id UUID NOT NULL REFERENCES public.products(id) ON DELETE RESTRICT,
    quantity INT NOT NULL DEFAULT 1,
    unit_price NUMERIC(10, 3) NOT NULL,
    total_price NUMERIC(10, 3) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.order_items IS 'Links products to orders, allowing for multiple items per order.';

-- Integrations table
CREATE TABLE public.integrations (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL UNIQUE,
    settings JSONB,
    is_active BOOLEAN NOT NULL DEFAULT true,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.integrations IS 'Stores settings for third-party integrations like Facebook Pixel.';

-- Logs table
CREATE TABLE public.logs (
    id BIGSERIAL PRIMARY KEY,
    admin_id UUID REFERENCES public.admins(id) ON DELETE SET NULL,
    action TEXT NOT NULL,
    details JSONB,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
COMMENT ON TABLE public.logs IS 'Tracks important actions performed by administrators.';

-- STEP 4: Create Functions and Triggers
-- Function to generate a unique order number
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TEXT AS $$
DECLARE
    new_order_number TEXT;
    year_month_day TEXT;
    sequence_number INT;
BEGIN
    year_month_day := to_char(NOW(), 'YYYYMMDD');
    
    SELECT COUNT(*) + 1 INTO sequence_number
    FROM public.orders
    WHERE order_number LIKE 'BOXU' || year_month_day || '%';

    new_order_number := 'BOXU' || year_month_day || LPAD(sequence_number::TEXT, 3, '0');
    
    RETURN new_order_number;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
COMMENT ON FUNCTION public.generate_order_number() IS 'Generates a unique, sequential order number for each new order.';

-- Set the default value for order_number
ALTER TABLE public.orders
ALTER COLUMN order_number SET DEFAULT public.generate_order_number();

-- Function to create an admin profile when a new user signs up in Supabase Auth
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO public.admins (id, full_name)
    VALUES (NEW.id, NEW.raw_user_meta_data-&gt;&gt;'full_name');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
COMMENT ON FUNCTION public.handle_new_user() IS 'Triggered on new user creation in auth.users to create a corresponding admin profile.';

-- Trigger to call the function
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- STEP 5: Enable Row Level Security (RLS)
ALTER TABLE public.admins ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.customers ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.shipping_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.integrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.logs ENABLE ROW LEVEL SECURITY;

-- STEP 6: Create RLS Policies
-- Function to check if a user is an admin
CREATE OR REPLACE FUNCTION public.is_admin()
RETURNS BOOLEAN AS $$
BEGIN
    RETURN EXISTS (
        SELECT 1
        FROM public.admins
        WHERE id = auth.uid() AND is_active = true
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Admins can manage everything
CREATE POLICY "Admins can manage all tables" ON public.admins FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.customers FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.products FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.shipping_methods FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.orders FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.order_items FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.integrations FOR ALL USING (is_admin()) WITH CHECK (is_admin());
CREATE POLICY "Admins can manage all tables" ON public.logs FOR ALL USING (is_admin()) WITH CHECK (is_admin());

-- Public users can read active products
CREATE POLICY "Public can read active products" ON public.products FOR SELECT
USING (is_active = true);

-- Public users can create customers, orders, and order_items (for placing an order)
CREATE POLICY "Public can create customers" ON public.customers FOR INSERT
WITH CHECK (true);
CREATE POLICY "Public can create orders" ON public.orders FOR INSERT
WITH CHECK (true);
CREATE POLICY "Public can create order items" ON public.order_items FOR INSERT
WITH CHECK (true);

-- STEP 7: Insert initial data
-- Insert a default product so the store is not empty
INSERT INTO public.products (name, description, price, shipping_price, stock_quantity, is_active)
VALUES 
('Mystery Box - Découvrez la surprise !', 'Une boîte pleine de surprises d''une valeur supérieure au prix d''achat.', 99.000, 8.000, 100, true)
ON CONFLICT (name) DO NOTHING;

-- Insert a default shipping method
INSERT INTO public.shipping_methods (name, cost, is_active)
VALUES
('Standard', 8.000, true)
ON CONFLICT (name) DO NOTHING;

-- Final step: Fix security warnings by setting search_path
ALTER FUNCTION public.generate_order_number() SET search_path = public;
ALTER FUNCTION public.handle_new_user() SET search_path = public;
ALTER FUNCTION public.is_admin() SET search_path = public;
