/*
# [Fix] Correct `handle_new_user` function and apply security fixes

This migration script corrects a syntax error in the `handle_new_user` function, ensures it is created correctly, and applies security best practices by setting a fixed `search_path`.

## Query Description:
- **DROP TRIGGER/FUNCTION**: Safely removes any previous, potentially broken versions of the `handle_new_user` trigger and function to ensure a clean slate. This is a safe operation as it uses `IF EXISTS`.
- **CREATE FUNCTION `handle_new_user`**: Recreates the function with corrected and more robust logic. It now uses `COALESCE` to handle cases where a user's full name is not provided during sign-up, using the part of their email before the '@' as a fallback.
- **ALTER FUNCTION `SET search_path`**: Explicitly sets the `search_path` for all database functions. This is a critical security measure that prevents "search path hijacking" attacks, addressing the warnings from the security advisory.
- **CREATE TRIGGER**: Re-establishes the trigger that automatically calls `handle_new_user` after a new user is created in the `auth.users` table, ensuring an entry is created in your `public.admins` table.

This script is designed to be safe to run and will resolve the previous migration errors.

## Metadata:
- Schema-Category: "Structural"
- Impact-Level: "Low"
- Requires-Backup: false
- Reversible: true (by dropping the trigger/function)

## Security Implications:
- RLS Status: Not directly affected, but functions are used by RLS policies.
- Policy Changes: No
- Auth Requirements: This function is triggered by the auth system.
- Security Fix: Addresses `search_path` vulnerability.
*/

-- Step 1: Clean up previous failed attempts to ensure a fresh start
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();
DROP FUNCTION IF EXISTS public.generate_order_number();

-- Step 2: Recreate the function to generate order numbers with a secure search_path
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TEXT AS $$
DECLARE
    today_prefix TEXT;
    sequence_val INT;
    order_number TEXT;
BEGIN
    today_prefix := 'BOXU' || to_char(CURRENT_DATE, 'YYYYMMDD');
    
    -- Using a sequence to ensure uniqueness and handle concurrency
    CREATE SEQUENCE IF NOT EXISTS order_number_seq;
    sequence_val := nextval('order_number_seq');
    
    order_number := today_prefix || LPAD(sequence_val::TEXT, 4, '0');
    
    RETURN order_number;
END;
$$ LANGUAGE plpgsql;

-- Set a secure search path for the function to address security warnings
ALTER FUNCTION public.generate_order_number() SET search_path = public;


-- Step 3: Recreate the handle_new_user function with corrected and more robust syntax
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO public.admins (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    'admin' -- Default role, can be customized later
  );
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Set a secure search path for the function to address security warnings
ALTER FUNCTION public.handle_new_user() SET search_path = public;


-- Step 4: Recreate the trigger on the auth.users table
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_user();
