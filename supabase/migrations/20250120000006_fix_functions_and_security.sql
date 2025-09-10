/*
          # [Operation Name] Fix Function Definitions and Security Paths
          [This script corrects errors from previous migrations by dropping and re-creating the `generate_order_number` and `handle_new_user` functions. It ensures they have the correct return types and applies the `search_path` security setting to resolve outstanding warnings.]

          ## Query Description: [This operation is safe and will not affect any existing data in your tables. It only modifies database functions. It first removes the old, problematic versions of the functions and their trigger, then creates the corrected versions. This is the standard and safe procedure for updating function definitions in PostgreSQL.]
          
          ## Metadata:
          - Schema-Category: ["Structural"]
          - Impact-Level: ["Low"]
          - Requires-Backup: [false]
          - Reversible: [false]
          
          ## Structure Details:
          - Drops and recreates function `public.generate_order_number`
          - Drops and recreates function `public.handle_new_user`
          - Drops and recreates trigger `on_auth_user_created` on `auth.users`
          
          ## Security Implications:
          - RLS Status: [Enabled]
          - Policy Changes: [No]
          - Auth Requirements: [None]
          - Fixes "Function Search Path Mutable" warnings by setting `search_path = 'public'`.
          
          ## Performance Impact:
          - Indexes: [None]
          - Triggers: [Recreated]
          - Estimated Impact: [Negligible. Affects only the creation of new orders and new admin users.]
          */

-- Step 1: Drop the trigger and functions if they exist to ensure a clean state.
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.generate_order_number();

-- Step 2: Re-create the handle_new_user function correctly.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS trigger AS $$
BEGIN
  -- Check if the new user has a 'super_admin' role in metadata
  IF NEW.raw_user_meta_data->>'role' = 'super_admin' THEN
    INSERT INTO public.admins (id, email, full_name, role)
    VALUES (
      NEW.id,
      NEW.email,
      NEW.raw_user_meta_data->>'full_name',
      'super_admin'
    );
  END IF;
  RETURN NEW;
END;
$$ LANGUAGE plpgsql 
SECURITY DEFINER
SET search_path = 'public';

-- Step 3: Re-create the trigger on the auth.users table.
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();

-- Step 4: Re-create the generate_order_number function correctly.
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS text AS $$
DECLARE
    today_prefix TEXT;
    sequence_number INT;
    order_number TEXT;
BEGIN
    today_prefix := 'BOXU' || to_char(CURRENT_DATE, 'YYYYMMDD');
    
    SELECT COUNT(*) + 1 INTO sequence_number
    FROM public.orders
    WHERE order_number LIKE today_prefix || '%';
    
    order_number := today_prefix || LPAD(sequence_number::TEXT, 3, '0');
    
    RETURN order_number;
END;
$$ LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = 'public';

-- Step 5: Ensure the default value for the order_number column is set.
-- This might be redundant if already set, but ALTER is idempotent.
ALTER TABLE public.orders
ALTER COLUMN order_number SET DEFAULT public.generate_order_number();
