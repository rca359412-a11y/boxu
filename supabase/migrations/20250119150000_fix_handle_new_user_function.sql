/*
# [Fix] Correct `handle_new_user` function and resolve migration errors

[This migration script corrects a syntax error in the `handle_new_user` function that caused the previous migration to fail. It replaces the faulty `IF/THEN` logic with a more robust `COALESCE` statement to handle the user's full name. It also includes the security fix for the function's search path.]

## Query Description: [This operation will drop and recreate the `handle_new_user` function and its associated trigger on the `auth.users` table. The previous version contained a syntax error. This corrected version ensures that new user sign-ups correctly populate the `public.admins` table. No existing user data will be affected, but this fix is critical for the user creation process to work as intended.]

## Metadata:
- Schema-Category: ["Structural"]
- Impact-Level: ["Medium"]
- Requires-Backup: [false]
- Reversible: [true]

## Structure Details:
- Drops trigger `on_auth_user_created` on `auth.users` if it exists.
- Drops function `public.handle_new_user()` if it exists.
- Recreates function `public.handle_new_user()` with corrected logic.
- Recreates trigger `on_auth_user_created` on `auth.users`.

## Security Implications:
- RLS Status: [Enabled]
- Policy Changes: [No]
- Auth Requirements: [The function runs with `SECURITY DEFINER` privileges to interact with the `auth.schema`.]

## Performance Impact:
- Indexes: [None]
- Triggers: [Recreates a trigger on `auth.users` table, which has a negligible performance impact on user creation.]
- Estimated Impact: [Low]
*/

-- Step 1: Drop the existing trigger and function if they exist to ensure a clean slate.
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
DROP FUNCTION IF EXISTS public.handle_new_user();

-- Step 2: Recreate the function with the corrected logic and security settings.
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  -- Insert a new row into the public.admins table, using the new user's details.
  -- Use COALESCE to safely handle cases where 'full_name' is not provided in the metadata,
  -- falling back to the user's email address or a default value.
  INSERT INTO public.admins (id, email, full_name, role)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.email, 'New Admin'),
    'admin' -- Assign a default role of 'admin'
  );
  RETURN NEW;
END;
$$;

-- Step 3: Recreate the trigger to call the function after a new user is created.
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION public.handle_new_user();
