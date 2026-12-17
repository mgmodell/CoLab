FROM docker.io/mariadb

COPY --chown=999:999 --chmod=755 containers/initDBs.sql /docker-entrypoint-initdb.d/init-privs.sql

ENV MYSQL_ROOT_PASSWORD=test

EXPOSE 3306

CMD ["mariadbd"]

