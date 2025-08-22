CREATE FUNCTION cn.flag_asset_sep_int() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 1;
END;
$$;