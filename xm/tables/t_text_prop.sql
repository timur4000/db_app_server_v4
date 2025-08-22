CREATE TABLE xm.t_text_prop (
    id_prop bigint NOT NULL,
    id_entity integer NOT NULL,
    id_object bigint NOT NULL,
    id_reg bigint NOT NULL,
    id_type_prop integer,
    id_status integer DEFAULT 0 NOT NULL,
    CONSTRAINT check_id_entity_must_be_greater_than_zero CHECK ((id_entity > 0)),
    CONSTRAINT check_id_reg_must_be_greater_than_zero CHECK ((id_reg > 0))
);
 
ALTER TABLE xm.t_text_prop ALTER COLUMN id_prop ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.t_text_prop_id_prop_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT t_text_prop_pkey PRIMARY KEY (id_prop);
 
CREATE INDEX index_text_properties_id_entity ON xm.t_text_prop USING btree (id_entity);
 
CREATE INDEX index_text_properties_id_object ON xm.t_text_prop USING btree (id_object);
 
CREATE INDEX index_text_properties_id_prop ON xm.t_text_prop USING btree (id_prop);
 
CREATE INDEX index_text_properties_type_prop ON xm.t_text_prop USING btree (id_type_prop);
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT h_text_properties_id_status_fkey FOREIGN KEY (id_status) REFERENCES xm.a_status(id_object);
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT t_text_prop_id_entity_fkey FOREIGN KEY (id_entity) REFERENCES xm.a_entity(id_entity) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT t_text_prop_id_reg_fkey FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg) ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT t_text_prop_id_status_fkey FOREIGN KEY (id_status) REFERENCES xm.a_status(id_object) ON UPDATE CASCADE ON DELETE CASCADE;
 
ALTER TABLE ONLY xm.t_text_prop
    ADD CONSTRAINT t_text_prop_id_type_prop_fkey FOREIGN KEY (id_type_prop) REFERENCES xc.c_text(id_object) ON UPDATE CASCADE ON DELETE CASCADE;