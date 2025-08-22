CREATE TABLE xm.a_boolean (
    id_object integer NOT NULL,
    f_code text NOT NULL
);
 
ALTER TABLE ONLY xm.a_boolean
    ADD CONSTRAINT a_boolean_pkey PRIMARY KEY (id_object);