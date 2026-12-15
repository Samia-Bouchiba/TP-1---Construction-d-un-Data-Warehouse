
-- Variante en flocon de la dimension Produit (3 tables normalisées).

CREATE SCHEMA IF NOT EXISTS flocon;

CREATE TABLE flocon.dim_categorie (
    categorie_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    categorie     VARCHAR(100) NOT NULL UNIQUE
);
CREATE TABLE flocon.dim_sous_categorie (
    sous_categorie_key BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    sous_categorie     VARCHAR(100) NOT NULL,
    categorie_key      BIGINT NOT NULL REFERENCES flocon.dim_categorie(categorie_key),
    UNIQUE (sous_categorie, categorie_key)
);
CREATE TABLE flocon.dim_produit (
    produit_key        BIGINT PRIMARY KEY,    de faits ne change pas
    produit_id         VARCHAR(20) NOT NULL UNIQUE,
    nom                VARCHAR(150),
    marque             VARCHAR(100),
    sous_categorie_key BIGINT NOT NULL REFERENCES flocon.dim_sous_categorie(sous_categorie_key)
);

INSERT INTO flocon.dim_categorie (categorie)
SELECT DISTINCT categorie FROM warehouse.dim_produit;

INSERT INTO flocon.dim_sous_categorie (sous_categorie, categorie_key)
SELECT DISTINCT p.sous_categorie, c.categorie_key
FROM warehouse.dim_produit p
JOIN flocon.dim_categorie c ON c.categorie = p.categorie;

INSERT INTO flocon.dim_produit (produit_key, produit_id, nom, marque, sous_categorie_key)
SELECT p.produit_key, p.produit_id, p.nom, p.marque, sc.sous_categorie_key
FROM warehouse.dim_produit p
JOIN flocon.dim_categorie c        ON c.categorie = p.categorie
JOIN flocon.dim_sous_categorie sc  ON sc.sous_categorie = p.sous_categorie
                                  AND sc.categorie_key = c.categorie_key;

SELECT c.categorie, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN flocon.dim_produit p         ON f.produit_key = p.produit_key
JOIN flocon.dim_sous_categorie sc ON p.sous_categorie_key = sc.sous_categorie_key
JOIN flocon.dim_categorie c       ON sc.categorie_key = c.categorie_key
GROUP BY c.categorie ORDER BY ca_eur DESC;
