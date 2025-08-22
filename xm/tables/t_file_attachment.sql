CREATE TABLE xm.t_file_attachment (
    id_attachment bigint NOT NULL,
    id_collection bigint NOT NULL,
    id_file bigint NOT NULL,
    id_type integer DEFAULT 0 NOT NULL,
    d_create timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    f_ext text DEFAULT ''::text NOT NULL,
    f_name text NOT NULL,
    f_group text NOT NULL,
    id_creator integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE xm.t_file_attachment ALTER COLUMN id_attachment ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.t_file_attachment_id_attachment_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.t_file_attachment
    ADD CONSTRAINT t_file_attachment_pkey PRIMARY KEY (id_attachment);
 
CREATE INDEX idx_file_attachment_1 ON xm.t_file_attachment USING hash (id_type);
 
CREATE INDEX idx_file_attachment_2 ON xm.t_file_attachment USING hash (f_group);
 
CREATE INDEX idx_file_attachment_3 ON xm.t_file_attachment USING hash (id_file);
 
CREATE INDEX idx_file_attachment_4 ON xm.t_file_attachment USING hash (id_collection);
 
ALTER TABLE ONLY xm.t_file_attachment
    ADD CONSTRAINT t_file_attachment_id_collection_fkey FOREIGN KEY (id_collection) REFERENCES xm.t_file_collection(id_collection);
 
ALTER TABLE ONLY xm.t_file_attachment
    ADD CONSTRAINT t_file_attachment_id_file_fkey FOREIGN KEY (id_file) REFERENCES xm.t_file_data(id_file);
 
ALTER TABLE ONLY xm.t_file_attachment
    ADD CONSTRAINT t_file_attachment_id_type_fkey FOREIGN KEY (id_type) REFERENCES xc.c_file(id_object);