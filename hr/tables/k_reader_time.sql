CREATE TABLE hr.k_reader_time (
    id_row bigint NOT NULL,
    d_row date DEFAULT CURRENT_DATE NOT NULL,
    epoch_antenna_msec bigint DEFAULT 0 NOT NULL,
    epoch_server_msec bigint DEFAULT 0 NOT NULL,
    diff_sec bigint DEFAULT 0 NOT NULL,
    compensation_sec integer DEFAULT 0 NOT NULL
);
 
ALTER TABLE hr.k_reader_time ALTER COLUMN id_row ADD GENERATED ALWAYS AS IDENTITY (
    SEQUENCE NAME hr.k_reader_time_id_row_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1
);
 
ALTER TABLE ONLY hr.k_reader_time
    ADD CONSTRAINT k_reader_time_pk PRIMARY KEY (id_row);