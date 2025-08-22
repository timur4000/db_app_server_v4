CREATE FUNCTION xm.f_person_name(name1 text, name2 text DEFAULT NULL::text, name3 text DEFAULT NULL::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN  ( TRIM( coalesce(name1, ''::TEXT) || ' ' || coalesce(name2, ''::TEXT) || ' ' || coalesce(name3, ''::TEXT)  ));
END;
$$;