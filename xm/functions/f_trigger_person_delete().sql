CREATE FUNCTION xm.f_trigger_person_delete() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
BEGIN

  IF OLD.id_person = 0 THEN
      RAISE EXCEPTION 'It is not allowed to delete the default object from this table!';
  END IF;

  RETURN OLD;

END;
$$;