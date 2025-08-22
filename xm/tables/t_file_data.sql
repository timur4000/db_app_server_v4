CREATE TABLE xm.t_file_data (
    id_file bigint NOT NULL,
    f_length integer DEFAULT 0 NOT NULL,
    d_create timestamp(0) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    f_hash text DEFAULT '?'::text NOT NULL,
    f_data bytea NOT NULL
);
 
ALTER TABLE xm.t_file_data ALTER COLUMN id_file ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME xm.t_file_data_id_file_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY xm.t_file_data
    ADD CONSTRAINT t_file_data_pkey PRIMARY KEY (id_file);
 
CREATE INDEX idx_table_file_data_1 ON xm.t_file_data USING hash (f_hash);
 
CREATE INDEX idx_table_file_data_2 ON xm.t_file_data USING hash (f_length);
 
CREATE TRIGGER trg_file_delete BEFORE DELETE ON xm.t_file_data FOR EACH ROW EXECUTE FUNCTION xm.f_trigger_file_delete();