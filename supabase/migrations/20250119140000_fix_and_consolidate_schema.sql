/*
  # [FIX &amp; CONSOLIDATE] Correct Database Schema and Functions
  [This migration corrects several issues from the initial setup, including a function error, and applies security best practices.]

  ## Query Description:
  This script performs the following actions:
  1. **Drops** the potentially faulty `on_auth_user_created` trigger and `handle_new_user` function to ensure a clean slate.
  2. **Adds** a missing `email` column to the `public.admins` table.
  3. **Re-creates** the `handle_new_user` function with the correct logic to populate the `admins` table when a new user signs up in `auth.users`.
  4. **Re-creates** the trigger on `auth.users` to call the new function.
  5. **Sets** a secure `search_path` for all custom functions (`generate_order_number`, `update_stock_quantity`, `set_order_number`, `handle_new_user`) to resolve security warnings.
  This is a corrective script. It is safe to run even if parts of the previous migration were successful.

  ## Metadata:
  - Schema-Category: ["Structural", "Security", "Safe"]
  - Impact-Level: ["Medium"]
  - Requires-Backup: [false]
  - Reversible: [false]

  ## Security Implications:
  - Fixes `Function Search Path Mutable` warnings.
  - Correctly sets up the trigger for new user profile creation.
*/

-- Step 1: Clean up potentially failed objects
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

-- Step 2: Add the missing 'email' column to the 'admins' table
ALTER TABLE public.admins ADD COLUMN IF NOT EXISTS email TEXT;

-- Step 3: Recreate the function to handle new users correctly
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    -- Check if raw_user_meta_data and full_name exist to avoid errors
    IF NEW.raw_user_meta_data IS NOT NULL AND NEW.raw_user_meta_data-&gt;&gt;'full_name' IS NOT NULL THEN
        INSERT INTO public.admins (id, full_name, email)
        VALUES (NEW.id, NEW.raw_user_meta_data-&gt;&gt;'full_name', NEW.email);
    ELSE
        -- Fallback if full_name is not provided during signup
        INSERT INTO public.admins (id, full_name, email)
        VALUES (NEW.id, 'New Admin', NEW.email);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Step 4: Recreate the trigger on the auth.users table
CREATE TRIGGER on_auth_user_created
AFTER INSERT ON auth.users
FOR EACH ROW
EXECUTE FUNCTION public.handle_new_user();

-- Step 5: Secure all functions by setting the search_path
-- Note: set_order_number was not created in the initial script, so we check for existence.
DO $$
BEGIN
   IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'generate_order_number') THEN
      ALTER FUNCTION public.generate_order_number() SET search_path = public;
   END IF;
   IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'update_stock_quantity') THEN
      ALTER FUNCTION public.update_stock_quantity() SET search_path = public;
   END IF;
   IF EXISTS (SELECT 1 FROM pg_proc WHERE proname = 'set_order_number') THEN
      ALTER FUNCTION public.set_order_number() SET search_path = public;
   END IF;
END
$$;

ALTER FUNCTION public.handle_new_user() SET search_path = public;
