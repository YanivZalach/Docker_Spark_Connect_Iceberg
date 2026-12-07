LOAD quack;
LOAD iceberg;
LOAD httpfs;
LOAD avro;

CREATE SECRET seaweedfs (
    TYPE s3,
    KEY_ID 'admin',
    SECRET 'password',
    REGION 'us-east-1',
    ENDPOINT 'seaweedfs:8333',
    URL_STYLE 'path',
    USE_SSL false
);

ATTACH 'warehouse' AS iceberg (
    TYPE iceberg,
    URI 'http://iceberg-rest:8181',
    AUTHORIZATION_TYPE 'none',
    TABLE_RESOLUTION 'eager',
    ACCESS_DELEGATION_MODE 'none'
);

CALL quack_serve('quack:0.0.0.0:9494', token = 'icegraph', allow_other_hostname = true, disable_ssl = true);
