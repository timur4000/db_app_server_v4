CREATE PROCEDURE xm.p_user_check(INOUT i_user integer, IN v_key text, IN v_req text, IN v_lang text, INOUT i_lang integer, INOUT o_error integer, INOUT o_res text, INOUT b_check boolean, INOUT v_unique_code text)
    LANGUAGE plpgsql
    AS $$
BEGIN

  CALL xm.p_user_check(i_user := i_user, v_key := v_key, v_req := v_req, v_lang := v_lang, i_lang := i_lang, o_error := o_error, o_res := o_res, b_check := b_check);

  v_unique_code := i_user::TEXT || '-' || fx.random_code(10);

END; $$;