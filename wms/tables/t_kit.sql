CREATE TABLE wms.t_kit (
    id_kit bigint NOT NULL,
    id_reg bigint NOT NULL,
    id_type_kit integer NOT NULL,
    id_location integer DEFAULT 0 NOT NULL,
    id_unit integer DEFAULT 0 NOT NULL,
    id_person1 integer DEFAULT 0 NOT NULL,
    id_person2 integer DEFAULT 0 NOT NULL,
    f_code text NOT NULL
);
 
ALTER TABLE wms.t_kit ALTER COLUMN id_kit ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME wms.t_kit_id_kit_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_f_code_key UNIQUE (f_code);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_pkey PRIMARY KEY (id_kit);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_location_fkey FOREIGN KEY (id_location) REFERENCES xc.c_location(id_object);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_person1_fkey FOREIGN KEY (id_person1) REFERENCES xm.h_person(id_person);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_person2_fkey FOREIGN KEY (id_person2) REFERENCES xm.h_person(id_person);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_type_kit_fkey FOREIGN KEY (id_type_kit) REFERENCES xc.c_kit(id_object);
 
ALTER TABLE ONLY wms.t_kit
    ADD CONSTRAINT t_kit_id_unit_fkey FOREIGN KEY (id_unit) REFERENCES xc.c_unit(id_object);