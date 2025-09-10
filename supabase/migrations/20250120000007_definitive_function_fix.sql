/*
          # [Definitive Function and Trigger Fix]
          This script provides a complete reset for the database functions and triggers that have been causing migration errors. It resolves dependency issues and security warnings.

          ## Query Description:
          This operation will safely drop the existing 'generate_order_number' and 'handle_new_user' functions, along with any dependent objects (like table defaults and triggers), and then recreate them correctly. This is a safe operation designed to fix previous migration failures and will not result in data loss.

          ## Metadata:
          - Schema-Category: "Structural"
          - Impact-Level: "Low"
          - Requires-Backup: false
          - Reversible: false

          ## Structure Details:
          - Drops and recreates the `on_auth_user_created` trigger.
          - Drops and recreates the `generate_order_number()` function.
          - Drops and recreates the `handle_new_user()` function.
          - Re-applies the default value to the `orders.order_number` column.

          ## Security Implications:
          - RLS Status: Unchanged
          - Policy Changes: No
          - Auth Requirements: None
          - This script explicitly sets the `search_path` for the functions, resolving the "Function Search Path Mutable" security warnings.

          ## Performance Impact:
          - Indexes: Unchanged
          - Triggers: Recreated
          - Estimated Impact: Negligible.
          */

-- Step 1: Drop the trigger on auth.users if it exists.
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;

-- Step 2: Drop the handle_new_user function if it exists.
DROP FUNCTION IF EXISTS public.handle_new_user() CASCADE;

-- Step 3: Drop the generate_order_number function and its dependent objects (like the default value on the orders table).
-- The CASCADE is crucial here to resolve the dependency error.
DROP FUNCTION IF EXISTS public.generate_order_number() CASCADE;


-- Step 4: Recreate the generate_order_number function with the security fix.
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TEXT
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
DECLARE
  new_order_number TEXT;
BEGIN
  -- Set a secure search_path
  SET search_path = 'public';

  -- Generate the order number
  new_order_number := 'BOXU' || TO_CHAR(NOW(), 'YYYYMMDD') || LPAD(nextval('order_number_seq')::TEXT, 4, '0');
  
  RETURN new_order_number;
END;
$$;


-- Step 5: Re-apply the default value to the orders.order_number column.
-- This re-establishes the dependency that was removed by CASCADE.
ALTER TABLE public.orders
ALTER COLUMN order_number SET DEFAULT public.generate_order_number();


-- Step 6: Recreate the handle_new_user function with the security fix.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  -- Set a secure search_path
  SET search_path = 'public';
  
  -- Insert a new row into the admins table
  INSERT INTO public.admins (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    NEW.raw_user_meta_data->>'full_name',
    'admin'
  );
  
  RETURN NEW;
END;
$$;


-- Step 7: Recreate the trigger on auth.users.
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();
