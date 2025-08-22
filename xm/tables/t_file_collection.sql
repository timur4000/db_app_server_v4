CREATE TABLE xm.t_file_collection (
    id_collection bigint NOT NULL,
    id_object bigint NOT NULL,
    id_reg bigint NOT NULL,
    id_entity integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE xm.t_file_collection ALTER COLUMN id_collection ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.t_file_collection_id_collection_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.t_file_collection
    ADD CONSTRAINT t_file_collection_pkey PRIMARY KEY (id_collection);
 
ALTER TABLE ONLY xm.t_file_collection
    ADD CONSTRAINT t_file_collection_uk_id_reg UNIQUE (id_reg);
 
CREATE INDEX idx_table_file_collection_2 ON xm.t_file_collection USING hash (id_object);
 
ALTER TABLE ONLY xm.t_file_collection
    ADD CONSTRAINT fk_t_file_collection_id_entity FOREIGN KEY (id_entity) REFERENCES xm.a_entity(id_entity);
 
ALTER TABLE ONLY xm.t_file_collection
    ADD CONSTRAINT fk_t_file_collection_id_reg FOREIGN KEY (id_reg) REFERENCES xm.a_reg(id_reg);