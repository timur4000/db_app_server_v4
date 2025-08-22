CREATE FUNCTION cn.flag_asset_sep_real() RETURNS integer
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 2;
END;
$$;