CREATE FUNCTION xm.f_access_key(v_access_key text, v_server text, v_client text) RETURNS integer
    LANGUAGE plpgsql
    AS $$
DECLARE

  v_result   INTEGER := 2;
  v_id_event BIGINT  := 0;
  v_expired  INTEGER := 0;
  v_diff     BIGINT  := 1000000000;  ---- Сколько секунд данный ключ находится в использовании ----
  v_seconds  INTEGER := 0;           ---- Количество секунд, по истечении которых ключ считается просроченным ----
  d_current  TIMESTAMP(3) := CURRENT_TIMESTAMP;

BEGIN

/*

Данная функция вернёт 

0 - если указан действующий    ACCESS KEY
1 - если указан просроченный   ACCESS KEY
2 - если указан несуществующий ACCESS KEY

Данная функция НЕ проверяет статус учётной записи пользователя.

*/

  v_seconds := 1 + xn.int4_sys_access_key_lifetime_seconds();

  SELECT
    id_event,
    is_expired,
    fn.date_diff('seconds', d_create, d_current)
  INTO 
    v_id_event, 
    v_expired, 
    v_diff
  FROM xm.sc_access
  WHERE k_access = v_access_key; 

  ----------------------------------------------------------------------------------------------------------
  
  IF v_id_event > 0 THEN
    v_result = CASE WHEN v_diff < v_seconds THEN 0 ELSE 1 END;  
  END IF;

  ----v_result := 0;

  RETURN v_result;

EXCEPTION WHEN OTHERS THEN
    
        RETURN 2;

END;
$$;