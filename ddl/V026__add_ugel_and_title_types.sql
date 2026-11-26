BEGIN;

CREATE TABLE ugel_types (
    id           BIGSERIAL     PRIMARY KEY,
    code         VARCHAR(20)   NOT NULL UNIQUE,
    description  VARCHAR(100)  NOT NULL,
    active       BOOLEAN       NOT NULL DEFAULT true,
    created_at   TIMESTAMP     NOT NULL DEFAULT now(),
    created_by   VARCHAR(100),
    updated_at   TIMESTAMP,
    updated_by   VARCHAR(100),
    version      BIGINT        NOT NULL DEFAULT 0
);

INSERT INTO ugel_types (code, description)
VALUES ('UGEL1', 'UGEL 1'),
       ('UGEL2', 'UGEL 2'),
       ('UGEL3', 'UGEL 3'),
       ('UGEL4', 'UGEL 4');

CREATE TABLE title_types (
    id           BIGSERIAL     PRIMARY KEY,
    code         VARCHAR(20)   NOT NULL UNIQUE,
    description  VARCHAR(100)  NOT NULL,
    active       BOOLEAN       NOT NULL DEFAULT true,
    created_at   TIMESTAMP     NOT NULL DEFAULT now(),
    created_by   VARCHAR(100),
    updated_at   TIMESTAMP,
    updated_by   VARCHAR(100),
    version      BIGINT        NOT NULL DEFAULT 0
);

INSERT INTO title_types (code, description)
VALUES ('ADM', 'Administrativo'),
       ('DOC', 'Docente');

ALTER TABLE customer_employment_info
    ADD COLUMN ugel_type_id  BIGINT REFERENCES ugel_types (id),
    ADD COLUMN title_type_id BIGINT REFERENCES title_types (id);

COMMIT;
