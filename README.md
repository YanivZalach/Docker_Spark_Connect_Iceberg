# Spark + Iceberg Demo Stack

A small Docker Compose environment for experimenting with Apache Spark and Apache Iceberg, with a Jupyter notebook server for running code against it.

## What's inside

```
.
├── docker-compose.yml           # The whole stack
├── docker/                      # Dockerfiles and service config
├── notebooks/
│   └── iceberg_demo_tables.ipynb # Notebook that creates demo Iceberg tables
└── data/                        # Hive warehouse for spark_catalog tables (created on first run)
```

## Services

- **spark-master**: Spark standalone master. Web UI at http://localhost:8080
- **spark-worker**: A worker attached to the master
- **postgres**: Postgres instance whose `hive_metastore` DB backs Spark's Hive metastore
- **seaweedfs**: S3-compatible object store holding the Iceberg warehouse in the `warehouse` bucket. S3 API at http://localhost:8333 (access key `admin`, secret `password`)
- **seaweedfs-init**: One-shot container that creates the `warehouse` bucket if it is missing
- **iceberg-rest**: Apache Iceberg REST catalog (`apache/iceberg-rest-fixture`) at http://localhost:8181. Supports format versions 1, 2, and 3. Its catalog state is a SQLite file in the `iceberg-rest-data` volume
- **spark-connect**: Spark Connect server with the Iceberg runtime, Iceberg AWS bundle, `hadoop-aws`, and Avro jars installed. Listens on `localhost:15002` (gRPC), Spark UI at http://localhost:4040. Its default `iceberg` catalog points to `iceberg-rest`, with table files in `s3://warehouse/`. `spark_catalog` is Spark's own Hive session catalog, used for non-Iceberg tables; its metastore is the `hive_metastore` database in `postgres`, and its table data lives in `./data/hive`
- **jupyter**: classic Jupyter Notebook UI via NbClassic (Python 3.12 with `pyspark[connect]` 3.5.4) at http://localhost:8888, no token. Notebooks are stored in `./notebooks` on the host
- **duckdb-server**: DuckDB 2.0.1 server speaking the Quack client-server protocol on `localhost:9494` (plain HTTP, token `icegraph`). It attaches `iceberg-rest` as the `iceberg` catalog, so clients need no catalog or S3 configuration

## Quick start

```bash
mkdir -p notebooks data
docker compose up --build
```

Then open http://localhost:8888 and run `iceberg_demo_tables.ipynb`.

## Querying with DuckDB

From any DuckDB 2.0 client:

```sql
INSTALL quack;
LOAD quack;
ATTACH 'quack:localhost:9494' AS remote (TOKEN 'icegraph', DISABLE_SSL true);
CONNECT remote;

SHOW ALL TABLES;
SELECT * FROM iceberg_snapshots('iceberg.default.events');
SELECT metadata_location FROM iceberg_load_table_response('iceberg.default.events');
```

`CONNECT` runs every following query on the server. `DISCONNECT` returns to the local database.

## Persistence

Iceberg catalog state lives in the `iceberg-rest-data` volume, Iceberg table files in the `seaweedfs-data` volume, the Hive metastore in the `postgres-data` volume, and Hive table files in `./data` on the host. All of them survive `docker compose down`, so tables are still there on the next `docker compose up`. To wipe everything:

```bash
docker compose down -v   # drops all named volumes
rm -rf data               # wipe the Hive warehouse
```

## Cleanup

```bash
docker compose down
```
