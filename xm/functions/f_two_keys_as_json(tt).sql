CREATE FUNCTION xm.f_two_keys_as_json(v_access_key text, v_refresh_key text) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN

    return (SELECT json_agg(query1) FROM ( SELECT v_access_key AS  "AccessKey", v_refresh_key AS  "RefreshKey") query1);

END;
$$;