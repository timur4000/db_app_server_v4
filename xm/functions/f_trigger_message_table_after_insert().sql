CREATE FUNCTION xm.f_trigger_message_table_after_insert() RETURNS trigger
    LANGUAGE plpgsql
    AS $$
DECLARE 

  v_text TEXT := '';

BEGIN

    v_text := SPLIT_PART(NEW.f_tag, '|', 1);

    INSERT INTO xm.a_message_txt (id_msg, id_lang, f_msg)  VALUES (NEW.id_msg, 1, v_text); ---- eng

    v_text := SPLIT_PART(NEW.f_tag, '|', 2);

    INSERT INTO xm.a_message_txt (id_msg, id_lang, f_msg)  VALUES (NEW.id_msg, 2, v_text); ---- rus
    INSERT INTO xm.a_message_txt (id_msg, id_lang, f_msg)  VALUES (NEW.id_msg, 3, v_text); ---- tuk


    RETURN NEW;
END;
$$;