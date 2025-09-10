/*
# [SECURITY FIX] Set Function Search Path
This migration secures existing database functions by explicitly setting their search_path. This resolves the "Function Search Path Mutable" security warning by preventing the functions from being manipulated to execute code from untrusted schemas.

## Query Description:
This operation re-creates two functions (`generate_order_number` and `handle_new_user`) to include a security setting. It is a safe, non-destructive operation that enhances database security. No data will be affected.

## Metadata:
- Schema-Category: "Safe"
- Impact-Level: "Low"
- Requires-Backup: false
- Reversible: true

## Structure Details:
- Modifies function: `public.generate_order_number()`
- Modifies function: `public.handle_new_user()`

## Security Implications:
- RLS Status: Unchanged
- Policy Changes: No
- Auth Requirements: None
- Fixes "Function Search Path Mutable" warning.
*/

-- Secure the generate_order_number function
CREATE OR REPLACE FUNCTION public.generate_order_number()
RETURNS TRIGGER AS $$
DECLARE
    today_prefix TEXT;
    sequence_val BIGINT;
    new_order_number TEXT;
BEGIN
    -- Configuration to prevent search path hijacking
    SET search_path = 'public';

    today_prefix := 'BOXU' || to_char(CURRENT_DATE, 'YYYYMMDD');
    
    -- Get the next value from the sequence
    SELECT nextval('public.order_number_seq') INTO sequence_val;

    -- Format the new order number
    new_order_number := today_prefix || lpad(sequence_val::TEXT, 4, '0');

    -- Assign it to the new order row
    NEW.order_number := new_order_number;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Secure the handle_new_user function
CREATE OR REPLACE FUNCTION public.handle_new_user()
RETURNS TRIGGER AS $$
DECLARE
    user_full_name TEXT;
    user_email TEXT;
BEGIN
    -- Configuration to prevent search path hijacking
    SET search_path = 'public';

    -- Extract full_name and email from the user metadata
    user_full_name := NEW.raw_user_meta_data->>'full_name';
    user_email := NEW.email;

    -- Insert into the public.admins table
    -- Only inserts if full_name is available in metadata
    IF user_full_name IS NOT NULL THEN
        INSERT INTO public.admins (id, full_name, email, role)
        VALUES (NEW.id, user_full_name, user_email, 'admin');
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;
