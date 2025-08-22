CREATE PROCEDURE xm.p_get_limit_and_offset(IN v_req text, IN v_limit_default integer, INOUT o_limit integer, INOUT o_offset integer, INOUT o_count_only integer)
    LANGUAGE plpgsql
    AS $$

BEGIN

  IF COALESCE(v_limit_default, 0) < 1 then
    v_limit_default := 100000;
  END IF;
    
  o_limit      := xm.f_json_nn_int4('Limit',      v_req);
  o_offset     := xm.f_json_nn_int4('Offset',     v_req);
  o_count_only := xm.f_json_nn_int4('CountOnly',  v_req);

  ---- o_count_only := xm.f_json_int4_v2('CountOnly', 'Count', 0, v_req);

  call xm.p_get_limit_and_offset
  (
      v_limit_default  := v_limit_default,
      o_limit          := o_limit,
      o_offset         := o_offset,
      o_count_only     := o_count_only
  );

END;
$$;