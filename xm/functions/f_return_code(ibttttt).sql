CREATE FUNCTION xm.f_return_code(v_number integer, v_id_object bigint, v_msg text, v_note text DEFAULT ''::text, v_request text DEFAULT ''::text, v_package text DEFAULT ''::text, v_comment text DEFAULT ''::text) RETURNS text
    LANGUAGE plpgsql
    AS $$
BEGIN
  RETURN xm.f_return_code
  (
   v_number    => v_number, 
   v_id_object => v_id_object, 
   v_id_event  => 0,
   v_msg       => v_msg,
   v_note      => v_note,
   v_request   => v_request,
   v_package   => v_package,
   v_comment   => v_comment
  );
END 
$$;