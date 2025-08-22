CREATE TABLE xm.t_registrar (
    id_object integer NOT NULL,
    id_reg bigint,
    f_code text NOT NULL,
    id_type integer NOT NULL,
    id_status integer NOT NULL,
    CONSTRAINT t_registrar_code_object_check CHECK ((f_code <> ''::text))
);
 
ALTER TABLE xm.t_registrar ALTER COLUMN id_object ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.t_registrar_id_object_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.t_registrar
    ADD CONSTRAINT t_registrar_code_object_key UNIQUE (f_code);
 
ALTER TABLE ONLY xm.t_registrar
    ADD CONSTRAINT t_registrar_pkey PRIMARY KEY (id_object);
 
ALTER TABLE ONLY xm.t_registrar
    ADD CONSTRAINT t_registrar_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_registrar
    ADD CONSTRAINT t_registrar_id_status_fkey FOREIGN KEY (id_status) REFERENCES xm.a_status(id_object);
 
ALTER TABLE ONLY xm.t_registrar
    ADD CONSTRAINT t_registrar_id_type_fkey FOREIGN KEY (id_type) REFERENCES xc.c_type_registrar(id_object) ON UPDATE CASCADE;