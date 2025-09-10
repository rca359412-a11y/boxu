/*
# [Fix Function Search Path]
This migration addresses security warnings by explicitly setting the `search_path` for database functions. This prevents potential hijacking of function execution by malicious actors who might create objects in other schemas.

## Query Description:
This operation alters existing functions to make them more secure. It does not modify any data and is considered a safe, non-destructive change. It ensures that functions only look for objects (tables, types, etc.) within the 'public' schema, improving security and stability.

## Metadata:
- Schema-Category: "Safe"
- Impact-Level: "Low"
- Requires-Backup: false
- Reversible: true

## Structure Details:
- Functions affected:
  - `public.generate_order_number()`
  - `public.handle_new_user()`

## Security Implications:
- RLS Status: Unchanged
- Policy Changes: No
- Auth Requirements: None
- Mitigates: `[WARN] Function Search Path Mutable` security advisory by hardening the functions against search path hijacking.

## Performance Impact:
- Indexes: None
- Triggers: None
- Estimated Impact: Negligible. May slightly improve performance by reducing schema lookup paths.
*/

ALTER FUNCTION public.generate_order_number()
SET search_path = 'public';

ALTER FUNCTION public.handle_new_user()
SET search_path = 'public';
