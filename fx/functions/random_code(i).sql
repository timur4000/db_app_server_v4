CREATE FUNCTION fx.random_code(v_length integer DEFAULT 32) RETURNS text
    LANGUAGE plpgsql
    AS $$
DECLARE
  chars TEXT [] := '{0,1,2,3,4,5,6,7,8,9,A,B,C,E,F,H,K,L,M,N,P,R,S,T,U,V,W,X,Y,Z}';
  result TEXT := '';
  i INTEGER := 0;

BEGIN

  FOR  i IN 1 .. v_length
  LOOP
  result := result || chars[1 + random() * (array_length(chars, 1) - 1)];
  END LOOP;
  RETURN result;
  
END;
$$;