CREATE FUNCTION cx.entity_person() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'person';
END;
$$;