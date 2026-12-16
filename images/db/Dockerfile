# strands-pg-db: postgres 17 with pgvector + postgis + pg_trgm.
#
# pgvector/pgvector:pg17-trixie is multi-arch (amd64 + arm64) and already has pgvector
# built. We add PostGIS from the PGDG apt repo. pg_trgm ships with postgres.
# pgai is optional and left out of the base image; add it downstream if you
# want trigger-based embedding sync.
#
# Tags: ghcr.io/<owner>/strands-pg-db:<version>

# Pinned to a Debian release: the bare pg17 tag moved bookworm -> trixie under the
# existing volume and changed glibc's collation. Changing this line
# needs a REINDEX DATABASE + ALTER DATABASE ... REFRESH COLLATION VERSION after.
FROM pgvector/pgvector:pg17-trixie

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
        postgresql-17-postgis-3 \
        postgresql-17-postgis-3-scripts \
 && rm -rf /var/lib/apt/lists/*

# CREATE EXTENSION statements live in migrations/001_init.sql so the same path
# works for fresh + existing databases.
