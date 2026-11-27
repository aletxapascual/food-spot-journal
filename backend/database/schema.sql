-- Food Spot Journal - PostgreSQL database script
-- 1) Create the database (run once, connected to the default "postgres" database):
--      CREATE DATABASE food_spot_journal;
-- 2) Connect to food_spot_journal and run the rest of this script.

CREATE TABLE IF NOT EXISTS categories (
    id   SERIAL PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE IF NOT EXISTS food_spots (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL,
    review      TEXT NOT NULL,
    latitude    DOUBLE PRECISION,
    longitude   DOUBLE PRECISION,
    category_id INTEGER NOT NULL REFERENCES categories (id),
    created_at  TIMESTAMP NOT NULL
);

CREATE TABLE IF NOT EXISTS visits (
    id           SERIAL PRIMARY KEY,
    spot_id      INTEGER NOT NULL REFERENCES food_spots (id) ON DELETE CASCADE,
    visit_date   DATE NOT NULL,
    price        NUMERIC(10, 2) NOT NULL CHECK (price >= 0),
    would_return BOOLEAN NOT NULL
);

-- Same categories and ids as the mobile app's local SQLite database.
INSERT INTO categories (id, name) VALUES
    (1, 'Tacos'), (2, 'Seafood'), (3, 'Snacks'), (4, 'Desserts'), (5, 'Drinks'), (6, 'Other')
ON CONFLICT (id) DO NOTHING;
SELECT setval('categories_id_seq', (SELECT MAX(id) FROM categories));
