CREATE FUNCTION xm.function_get_id_person_for_event_log(vi_person integer, vx_login text) RETURNS integer
    LANGUAGE plpgsql
    AS $$

DECLARE  x_result INTEGER;

BEGIN

  WITH ---- Эта функция пытается найти самый подходящий id_person_event для данного пользователя для записи в лог событий ----

    b1 AS
    (
     select * FROM xm.h_event_person WHERE id_person = vi_person ORDER BY id_person_event  
    ),

    b2 as
    (
      SELECT 
      b1.id_person, a1.* 
      FROM        (select * from xm.h_event_person_txt where f_login = vx_login) a1 
      INNER JOIN                                                                 b1 ON a1.id_person_event = b1.id_person_event 
      ORDER BY  b1.id_person, b1.id_person_event, a1.id_lang
    ),

    b3 as
    (
      SELECT * FROM xm.v_person_names_v2  WHERE id_person = vi_person
    )

  SELECT MAX(id_person_event) INTO x_result FROM
    (
      SELECT   b2.id_person_event, SUM( CASE WHEN b3.id_person IS NULL THEN 1 ELSE 0 END )  AS flag_error ---- Показывает наличие несовпадений ----

      FROM     b2 LEFT JOIN b3

      ON       
      b2.id_lang   = b3.id_lang 
      AND 
      b2.id_person = b3.id_person 
      AND 
      b2.person_sn = b3.person_sn 
      AND 
      b2.person_fn = b3.person_fn

      GROUP BY b2.id_person_event

      ORDER BY b2.id_person_event

    ) query1

  WHERE query1.flag_error = 0;

  RETURN COALESCE(x_result, 0);
  
END;
$$;