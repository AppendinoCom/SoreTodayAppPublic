-- Supabase security advisor 0011 (function_search_path_mutable): a function without a fixed search
-- path resolves names through the caller's. `app.enable_owner_access` only names objects fully
-- qualified (the regclass argument prints with its schema, `auth.uid()`), so an empty search path
-- changes nothing it does and closes the warning.
alter function app.enable_owner_access(regclass) set search_path = '';
