CREATE FUNCTION xm.f_generate_new_key() RETURNS bigint
    LANGUAGE plpgsql
    AS $$

DECLARE

  v_result BIGINT;

BEGIN

  /*
  
  CREATE SEQUENCE  
  IF NOT EXISTS  xm.sequence_main   AS BIGINT 
  INCREMENT BY  1 
  MINVALUE 0   NO MAXVALUE 
  START WITH 1 CYCLE;  
  
  */


  SELECT

    nextval('sequence_main') INTO v_result;

  RETURN v_result;

END;
$$;