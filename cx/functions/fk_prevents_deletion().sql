CREATE FUNCTION cx.fk_prevents_deletion() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN

  RETURN ('The object you selected was not deleted because there are links to this object from another database table'::TEXT);

END;
$$;