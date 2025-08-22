CREATE PROCEDURE xm.p_user_select_inner(INOUT o_list text, INOUT o_res text, INOUT o_error integer, IN v_info text, IN i_invoker integer, IN i_lang integer, IN v_lang text, IN v_key text, IN v_req text, IN v_code text, IN vi_person integer)
    LANGUAGE plpgsql
    AS $$

DECLARE  x_empty TEXT := ''::TEXT;

BEGIN ---- Выбрать одну персону по идентификатору ----

call xm.p_user_select_inner
(
o_list    := o_list,
o_res     := o_res,
o_error   := o_error,
v_info    := v_info,
i_invoker := i_invoker,
i_lang    := i_lang,
v_lang    := v_lang,
v_key     := v_key,
v_req     := v_req,
v_code    := v_code,

vi_person  := vi_person,

vi_status  := 0,
vi_gen     := 0,
vi_cat     := 0,
vi_pos     := 0,
vi_unit    := 0,
vi_role    := 0,
vi_age_min := 0,
vi_age_max := 0,

vi_has_login   := 0,

vi_person_acc  := 1,
vi_service_acc := 1,
  
vi_count       := 0,
vi_offset      := 0,
vi_limit       := 0,

vx_login       := x_empty,
vx_person_sn   := x_empty,
vx_person_fn   := x_empty,
vx_person_code := x_empty,
vx_person_bar  := x_empty,
vx_person_rfid := x_empty
);

END;
$$;