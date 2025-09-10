/*
          # [Security Fix] Set Function Search Path
          This migration script enhances security by explicitly setting the `search_path` for existing database functions. This mitigates the risk of search path hijacking attacks, where a function could be tricked into executing malicious code from an untrusted schema.

          ## Query Description:
          - This operation alters two existing functions: `generate_order_number()` and `handle_new_user()`.
          - It adds `SET search_path = 'public'` to each function's configuration.
          - This is a safe, non-destructive change that does not affect existing data or the functions' intended logic.

          ## Metadata:
          - Schema-Category: "Safe"
          - Impact-Level: "Low"
          - Requires-Backup: false
          - Reversible: true

          ## Structure Details:
          - Functions affected: `public.generate_order_number`, `public.handle_new_user`

          ## Security Implications:
          - RLS Status: Unchanged
          - Policy Changes: No
          - Auth Requirements: None
          - This change resolves the 'Function Search Path Mutable' security advisory.

          ## Performance Impact:
          - Indexes: None
          - Triggers: None
          - Estimated Impact: Negligible performance impact.
          */

ALTER FUNCTION public.generate_order_number()
SET search_path = 'public';

ALTER FUNCTION public.handle_new_user()
SET search_path = 'public';
