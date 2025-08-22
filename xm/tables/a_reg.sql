CREATE TABLE xm.a_reg (
    id_reg bigint NOT NULL,
    id_entity integer DEFAULT 0 NOT NULL,
    id_object bigint DEFAULT '-1'::integer NOT NULL,
    CONSTRAINT a_reg_id_object_check CHECK ((id_object > '-2'::integer))
);
 
ALTER TABLE xm.a_reg ALTER COLUMN id_reg ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.a_reg_id_reg_seq
    START WITH 0
    INCREMENT BY 1
    MINVALUE 0
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.a_reg
    ADD CONSTRAINT a_reg_composite_unique_key UNIQUE (id_entity, id_object);
 
ALTER TABLE ONLY xm.a_reg
    ADD CONSTRAINT a_reg_pkey PRIMARY KEY (id_reg);
 
ALTER TABLE ONLY xm.a_reg
    ADD CONSTRAINT a_reg_id_entity_fkey FOREIGN KEY (id_entity) REFERENCES xm.a_entity(id_entity) ON DELETE CASCADE;