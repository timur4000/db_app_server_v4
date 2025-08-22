CREATE FUNCTION xm.f_trigger_file_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF OLD.id_file = 0
    THEN
      RAISE EXCEPTION 'It is not allowed to delete the default object from this table!';
  END IF;

  RETURN OLD;

END;
$$;