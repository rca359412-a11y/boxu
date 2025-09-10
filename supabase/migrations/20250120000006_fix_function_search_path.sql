/*
          # [Function Security] Set Search Path for Database Functions
          [This migration secures the `generate_order_number` and `handle_new_user` functions by explicitly setting the `search_path`. This is a critical security measure to prevent "search path hijacking," where a malicious user could potentially create objects in a public schema that trick the function into executing unintended code. This change is safe and does not affect existing data, but it is essential for the security and stability of the database.]

          ## Query Description: [This operation will safely drop and re-create the existing database functions to apply a critical security update. By setting a fixed `search_path`, we ensure that the functions cannot be manipulated through other schemas, resolving the "Function Search Path Mutable" security warning. No data will be lost, and the application's functionality will remain unchanged.]
          
          ## Metadata:
          - Schema-Category: "Safe"
          - Impact-Level: "Low"
          - Requires-Backup: false
          - Reversible: true
          
          ## Structure Details:
          - Drops the `generate_order_number` function and its dependent default value on the `orders` table.
          - Drops the `handle_new_user` function and its dependent trigger on the `auth.users` table.
          - Re-creates both functions with `SET search_path = 'public'`.
          - Re-creates the trigger and table default.
          
          ## Security Implications:
          - RLS Status: Unchanged
          - Policy Changes: No
          - Auth Requirements: None
          - Resolves: "Function Search Path Mutable" security warning.
          
          ## Performance Impact:
          - Indexes: None
          - Triggers: Re-created (no performance change)
          - Estimated Impact: Negligible. This is a one-time structural change.
          */

-- Drop dependent objects first
ALTER TABLE public.orders ALTER COLUMN order_number DROP DEFAULT;
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Drop the functions
DROP FUNCTION IF EXISTS public.generate_order_number();
DROP FUNCTION IF EXISTS public.handle_new_user();

-- Re-create the generate_order_number function with a secure search path
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS text
LANGUAGE plpgsql
AS $$
DECLARE
    new_order_number TEXT;
    year_month_day TEXT;
    sequence_number INT;
BEGIN
    year_month_day := to_char(CURRENT_DATE, 'YYYYMMDD');
    
    SELECT COALESCE(
        MAX(SUBSTRING(order_number, 14)::INT), 0
    ) + 1
    INTO sequence_number
    FROM public.orders
    WHERE order_number LIKE 'BOXU-' || year_month_day || '-%';

    new_order_number := 'BOXU-' || year_month_day || '-' || LPAD(sequence_number::TEXT, 4, '0');
    
    RETURN new_order_number;
END;
$$;

-- Set the secure search path for the function
ALTER FUNCTION public.generate_order_number() SET search_path = 'public';

-- Re-apply the default value to the orders table
ALTER TABLE public.orders ALTER COLUMN order_number SET DEFAULT public.generate_order_number();

-- Re-create the handle_new_user function with a secure search path
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  -- Insert into admins table
  INSERT INTO public.admins (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    NEW.raw_user_meta_data->>'full_name',
    'admin'
  );
  
  -- Insert into customers table if it's a regular user
  IF NEW.raw_user_meta_data IS NOT NULL AND NEW.raw_user_meta_data->>'full_name' IS NOT NULL THEN
    INSERT INTO public.customers (id, full_name, email)
    VALUES (
        NEW.id,
        NEW.raw_user_meta_data->>'full_name',
        NEW.email
    );
  END IF;

  RETURN NEW;
END;
$$;

-- Set the secure search path for the function
ALTER FUNCTION public.handle_new_user() SET search_path = 'public';

-- Re-create the trigger on the auth.users table
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
