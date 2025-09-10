/*
          # [Function Security Fix]
          This script resolves the 'Function Search Path Mutable' security warnings by safely dropping and recreating the functions with an explicit search_path.

          ## Query Description: 
          This operation will temporarily drop two database functions (`generate_order_number`, `handle_new_user`) and their associated trigger, then immediately recreate them with the correct, secure configuration. There is no risk to existing data as this only affects the function definitions.

          ## Metadata:
          - Schema-Category: "Safe"
          - Impact-Level: "Low"
          - Requires-Backup: false
          - Reversible: true
          
          ## Structure Details:
          - Drops function `generate_order_number()`
          - Drops function `handle_new_user()`
          - Drops trigger `on_auth_user_created` on `auth.users`
          - Recreates all of the above with `SET search_path = 'public'`.
          
          ## Security Implications:
          - RLS Status: Unchanged
          - Policy Changes: No
          - Auth Requirements: None
          - Fixes 'Function Search Path Mutable' vulnerability.
          
          ## Performance Impact:
          - Indexes: None
          - Triggers: Recreated
          - Estimated Impact: Negligible. A brief moment where the functions are unavailable, which is not an issue during a migration.
          */

-- Drop existing trigger and functions to allow recreation
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.generate_order_number();

-- Recreate the order number generation function with a secure search path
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
        MAX(SUBSTRING(order_number FROM 13)::INT), 0
    ) + 1
    INTO sequence_number
    FROM public.orders
    WHERE order_number LIKE 'BOXU-' || year_month_day || '%';

    new_order_number := 'BOXU-' || year_month_day || '-' || LPAD(sequence_number::TEXT, 4, '0');
    
    RETURN new_order_number;
END;
$$;

-- Set the search path securely for the function
ALTER FUNCTION public.generate_order_number() SET search_path = 'public';

-- Recreate the new user handler function with a secure search path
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
    'admin' -- Default role, can be adjusted
  );

  -- Insert into customers table if they don't exist
  IF NEW.raw_user_meta_data IS NOT NULL AND NEW.raw_user_meta_data->>'full_name' IS NOT NULL THEN
    INSERT INTO public.customers (id, email, full_name)
    VALUES (
        NEW.id,
        NEW.email,
        NEW.raw_user_meta_data->>'full_name'
    )
    ON CONFLICT (id) DO NOTHING;
  END IF;
  
  RETURN NEW;
END;
$$;

-- Set the search path securely for the function
ALTER FUNCTION public.handle_new_user() SET search_path = 'public';

-- Re-create the trigger on the auth.users table
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
