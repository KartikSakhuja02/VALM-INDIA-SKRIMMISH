#!/bin/bash
# Create a separate PostgreSQL database/user with the same schema as the main bot setup.
# Usage:
#   ./create_separate_postgres_db.sh <db_name> <db_user> <db_password>
# Example:
#   ./create_separate_postgres_db.sh valmindiaqueue_alt valmbot_alt StrongPass123

set -e

DB_NAME="$1"
DB_USER="$2"
DB_PASS="$3"

if [[ -z "$DB_NAME" || -z "$DB_USER" || -z "$DB_PASS" ]]; then
    echo "Usage: $0 <db_name> <db_user> <db_password>"
    exit 1
fi

if [[ ! -f "schema.sql" ]]; then
    echo "❌ schema.sql not found in current directory."
    echo "Run this script from the project root."
    exit 1
fi

echo "=================================================="
echo "Creating separate PostgreSQL database"
echo "=================================================="
echo "Database: $DB_NAME"
echo "User:     $DB_USER"
echo ""

sudo systemctl enable postgresql >/dev/null 2>&1 || true
sudo systemctl start postgresql

sudo -u postgres psql -v ON_ERROR_STOP=1 <<SQL
DO
\$\$
BEGIN
   IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = '${DB_USER}') THEN
      CREATE ROLE ${DB_USER} LOGIN PASSWORD '${DB_PASS}';
   ELSE
      ALTER ROLE ${DB_USER} WITH LOGIN PASSWORD '${DB_PASS}';
   END IF;
END
\$\$;
SQL

if sudo -u postgres psql -tAc "SELECT 1 FROM pg_database WHERE datname='${DB_NAME}'" | grep -q 1; then
    echo "Database ${DB_NAME} already exists. Reusing it."
else
    sudo -u postgres createdb "$DB_NAME"
fi

sudo -u postgres psql -v ON_ERROR_STOP=1 <<SQL
GRANT ALL PRIVILEGES ON DATABASE ${DB_NAME} TO ${DB_USER};
SQL

sudo -u postgres psql -d "$DB_NAME" -v ON_ERROR_STOP=1 <<SQL
GRANT ALL ON SCHEMA public TO ${DB_USER};
SQL

# Apply the same schema used by the main setup.
sudo -u postgres psql -d "$DB_NAME" -v ON_ERROR_STOP=1 -f schema.sql

echo ""
echo "=================================================="
echo "✅ Separate PostgreSQL database ready"
echo "=================================================="
echo "Use this DATABASE_URL in your .env:"
echo "DATABASE_URL=postgresql://${DB_USER}:${DB_PASS}@localhost/${DB_NAME}"
echo ""