-- schema.sql
-- Checkpoint: Schema Design
--
-- Scenario: A cooking platform where chefs publish recipes.
--   - Chefs have a name, hometown, and specialty cuisine.
--   - Each chef can author many recipes.
--   - Each recipe has a title, description, and cook time in minutes.
--   - Recipes use ingredients. An ingredient has a name and a unit (e.g. 'cups', 'grams').
--   - A single recipe uses many ingredients, and the same ingredient can appear
--     in many different recipes. The association also stores the quantity used.
--
-- Your task:
--   Part 1 — Design the schema. Write DROP, CREATE, and INSERT statements below.
--   Part 2 — Write SQL queries to answer the 5 questions at the bottom of this file.
--
-- Run your file to verify it works without errors:
--   Mac:     psql -f schema.sql
--   Windows: sudo -u postgres psql -f schema.sql
--
-- Run it a second time to confirm it still works cleanly.

-- ============================================================
-- Step 1: Create the database and connect to it
-- ============================================================

DROP DATABASE IF EXISTS cooking_db;
CREATE DATABASE cooking_db;
\c cooking_db

-- ============================================================
-- Step 2: Drop tables in reverse dependency order
-- (most dependent first, so foreign key constraints aren't violated)
-- ============================================================
DROP TABLE IF EXISTS recipe_ingredients;
DROP TABLE IF EXISTS recipes;
DROP TABLE IF EXISTS ingredients;
DROP TABLE IF EXISTS chefs;

-- ============================================================
-- Step 3: Create tables in dependency order
-- (parent tables first, then tables that reference them)
--
-- Requirements:
--   [ ] Every table has a SERIAL PRIMARY KEY named after the table (e.g. chef_id)
--   [ ] All columns have appropriate data types
--   [ ] Foreign key columns use REFERENCES other_table(other_table_id)
--   [ ] The association table has UNIQUE (col1, col2) on its two foreign key columns
--   [ ] At least two columns across the schema have NOT NULL constraints
-- ============================================================
CREATE TABLE chefs (
    chef_id     SERIAL PRIMARY KEY,
    name        TEXT   NOT NULL,
    hometown    TEXT   NOT NULL,
    cuisine     TEXT   NOT NULL
);

CREATE TABLE ingredients (
    ingredient_id   SERIAL PRIMARY KEY,
    name            TEXT NOT NULL,
    unit            TEXT NOT NULL
);

CREATE TABLE recipes (
    recipe_id       SERIAL PRIMARY KEY,
    chef_id         INT NOT NULL REFERENCES chefs(chef_id),
    title           TEXT NOT NULL,
    description     TEXT,
    cook_time       INT NOT NULL
);

CREATE TABLE recipe_ingredients (
    recipe_ingredient_id    SERIAL PRIMARY KEY,
    recipe_id               INT NOT NULL REFERENCES recipes(recipe_id),
    ingredient_id           INT NOT NULL REFERENCES ingredients(ingredient_id),
    quantity                INT NOT NULL,
    UNIQUE (recipe_id, ingredient_id)
);

-- ============================================================
-- Step 4: Seed each table with at least 3 rows of realistic data
-- ============================================================
INSERT INTO chefs (name, hometown, cuisine) VALUES
('Shimul Zaman', 'Bogura, Bangladesh', 'Bengali'),
('Huh Yunjin', 'Seoul, Korea', 'Korean'),
('Priya Nair', 'Chennai, India', 'South Indian'),
('Alex Johnson', 'New York, USA', 'Fusion');

INSERT INTO ingredients (name, unit) VALUES
('mustard oil', 'tablespoons'),
('hilsha fish', 'grams'),
('turmeric', 'teaspoons'),
('gochugaru', 'tablespoons'),
('napa cabbage', 'grams'),
('garlic', 'cloves'),
('rice flour', 'cups'),
('coconut', 'cups'),
('green chilli', 'whole');

INSERT INTO recipes (chef_id, title, description, cook_time) VALUES
(1, 'Ilish Bhapa', 'Steamed hilsa fish in mustard-chili sauce.', 30),
(2, 'Kimchi','Fermented napa cabbage with Korean spices.', 40),
(3, 'Appam', 'Soft rice flour crepes with a crispy lacy edge.', 25),
(4, 'Ramen', 'Noodle soup with meat and vegetables.', 35);

INSERT INTO recipe_ingredients (recipe_id, ingredient_id, quantity) VALUES
(1, 2, 300),     --Ilish Bhapa: hilsha fish, 300 grams
(1, 1, 3),       --Ilish Bhapa: mustard oil, 3 tablespoons
(1, 3, 1),       --Ilish Bhapa: turmeric, 1 tablespoon
(1, 6, 2),       --Ilish Bhapa: garlic, 2 cloves
(2, 5, 500),     --Kimchi: napa cabbage, 500 grams
(2, 4, 3),       --Kimchi: gochugaru, 3 tablespoons
(2, 6, 6),       --Kimchi: garlic, 6 cloves
(3, 7, 2),       --Appam: rice flour, 2 cups
(3, 8, 1),       --Appam: coconut, 1 cup
(3, 9, 2),       --Appam: green chilli, 2 whole
(3, 6, 3),       --Appam: garlic, 3 cloves
(4, 7, 3),       --Ramen: rice flour, 3 cups
(4, 6, 4),       --Ramen: garlic, 4 cloves
(4, 1, 2);       --Ramen: mustard oil, 2 tablespoons


-- ============================================================
-- Step 5: Write queries to answer each question below
-- ============================================================

-- Question 1:
-- What recipes has the chef named 'Shimul Zaman' authored?
-- Show the recipe title and cook time in minutes.
SELECT recipes.title, recipes.cook_time
FROM recipes
INNER JOIN chefs ON recipes.chef_id = chefs.chef_id
WHERE chefs.name = 'Shimul Zaman';

-- Question 2:
-- What ingredients does the recipe titled 'Kimchi' use?
-- Show the ingredient name, unit, and quantity.
SELECT ingredients.name, ingredients.unit, recipe_ingredients.quantity
FROM recipe_ingredients
INNER JOIN ingredients ON recipe_ingredients.ingredient_id = ingredients.ingredient_id
INNER JOIN recipes ON recipe_ingredients.recipe_id = recipes.recipe_id
WHERE recipes.title = 'Kimchi';

-- Question 3:
-- How many recipes has each chef authored?
-- Show the chef's name and their recipe count.
-- Order by recipe count from highest to lowest.
SELECT chefs.name, COUNT(recipes.recipe_id) AS recipe_count
FROM chefs
LEFT JOIN recipes ON chefs.chef_id = recipes.chef_id
GROUP BY chefs.chef_id, chefs.name
ORDER BY recipe_count DESC;

-- Question 4:
-- Which ingredients are used in more than 3 recipes?
-- Show the ingredient name and the number of recipes it appears in.
SELECT ingredients.name, COUNT(recipe_ingredients.recipe_id) AS recipe_count
FROM ingredients
INNER JOIN recipe_ingredients ON ingredients.ingredient_id = recipe_ingredients.ingredient_id
GROUP BY ingredients.ingredient_id, ingredients.name
HAVING COUNT(recipe_ingredients.recipe_id) > 3;