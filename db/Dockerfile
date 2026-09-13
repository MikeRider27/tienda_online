FROM postgres:16-alpine
COPY entrypoint.sh /entrypoint.sh
COPY 00-create-databases.sql /sql/00-create-databases.sql
RUN chmod +x /entrypoint.sh
ENTRYPOINT ["/entrypoint.sh"]
