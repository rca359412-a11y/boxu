/*
  # [SECURITY] Set Function Search Path

  This migration fixes the 'Function Search Path Mutable' security warning by explicitly setting the `search_path` for the `generate_order_number` and `handle_new_user` functions. This enhances security by preventing the functions from being hijacked by malicious schemas.

  ## Query Description:
  - This is a safe, non-destructive operation.
  - It modifies the metadata of two existing functions without altering their logic or impacting any data.
  - No backup is required.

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
  - Fixes 'Function Search Path Mutable' warning.

  ## Performance Impact:
  - Indexes: None
  - Triggers: None
  - Estimated Impact: Negligible.
*/

-- Set search_path for the order number generation function
ALTER FUNCTION public.generate_order_number() SET search_path = public;

-- Set search_path for the new user handler function
ALTER FUNCTION public.handle_new_user() SET search_path = public;
