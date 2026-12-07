FROM duckdb/duckdb:2.0.1
ENV HOME=/root
RUN ["/duckdb", "-c", "INSTALL quack; INSTALL iceberg; INSTALL httpfs; INSTALL avro;"]
COPY docker/duckdb-server/init.sql /init.sql
ENTRYPOINT ["/duckdb", "-init", "/init.sql"]
