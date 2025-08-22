CREATE FUNCTION cx.code_lang_eng() RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN 'eng';
END;
$$;