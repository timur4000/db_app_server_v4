CREATE FUNCTION fx.ml_person_fn(v_id_person integer) RETURNS text
    LANGUAGE plpgsql
    AS $$

BEGIN 

RETURN
(
SELECT STRING_AGG(a1.f_code || cx.separator1() || COALESCE(a2.person_fn, ''), cx.separator2()) AS localized_fn 
FROM xm.a_lang a1
LEFT JOIN (SELECT * FROM xm.h_person_txt WHERE id_person = v_id_person) a2
ON a1.id_object = a2.id_lang 
WHERE a1.id_object > 0
);

END;
$$;