CREATE FUNCTION cx.entity_user() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'person';
END;
$$;