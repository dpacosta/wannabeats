-- Create wannabeats user and database if not exists
CREATE USER wannabeats WITH PASSWORD 'wannabeatspass' CREATEDB;
GRANT ALL PRIVILEGES ON DATABASE wannabeats_db TO wannabeats;

-- Connect to wannabeats_db and grant schema privileges
\c wannabeats_db
GRANT ALL ON SCHEMA public TO wannabeats;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO wannabeats;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO wannabeats;
