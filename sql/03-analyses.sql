

-- Exemple du sujet : CA par année
SELECT d.annee, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_date d ON f.date_key = d.date_key
GROUP BY d.annee ORDER BY d.annee;

-- 1) CA global
SELECT SUM(chiffre_affaires) AS ca_global_eur FROM warehouse.fact_ventes;

-- 2) CA par mois
SELECT d.annee, d.mois, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_date d ON f.date_key = d.date_key
GROUP BY d.annee, d.mois
ORDER BY d.annee, d.mois;

-- 3) CA par région
SELECT m.region, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_magasin m ON f.magasin_key = m.magasin_key
GROUP BY m.region
ORDER BY ca_eur DESC;

-- 4) CA par catégorie
SELECT p.categorie, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_produit p ON f.produit_key = p.produit_key
GROUP BY p.categorie
ORDER BY ca_eur DESC;

-- 5) Les 10 produits les plus vendus (en quantité)
SELECT p.produit_id, p.nom, p.categorie, SUM(f.quantite) AS quantite_vendue
FROM warehouse.fact_ventes f
JOIN warehouse.dim_produit p ON f.produit_key = p.produit_key
GROUP BY p.produit_id, p.nom, p.categorie
ORDER BY quantite_vendue DESC, p.produit_id
LIMIT 10;

-- 6) Les 10 clients qui génèrent le plus de CA
SELECT c.client_id, c.nom, c.segment, SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_client c ON f.client_key = c.client_key
GROUP BY c.client_id, c.nom, c.segment
ORDER BY ca_eur DESC, c.client_id
LIMIT 10;

-- 7) Marge par magasin
SELECT m.magasin_id, m.nom, m.region, SUM(f.marge) AS marge_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_magasin m ON f.magasin_key = m.magasin_key
GROUP BY m.magasin_id, m.nom, m.region
ORDER BY marge_eur DESC;

-- 8) Panier moyen = CA / nombre de commandes distinctes
SELECT ROUND(SUM(chiffre_affaires) / COUNT(DISTINCT commande_id), 2) AS panier_moyen_eur
FROM warehouse.fact_ventes;

-- 9) Taux de marge sur CA (%) = 100 x somme des marges / somme du CA
SELECT ROUND(100 * SUM(marge) / NULLIF(SUM(chiffre_affaires), 0), 2) AS taux_marge_pct
FROM warehouse.fact_ventes;

-- 10) Classement des magasins par CA décroissant
SELECT RANK() OVER (ORDER BY SUM(f.chiffre_affaires) DESC) AS rang,
       m.magasin_id, m.nom, m.region,
       SUM(f.chiffre_affaires) AS ca_eur
FROM warehouse.fact_ventes f
JOIN warehouse.dim_magasin m ON f.magasin_key = m.magasin_key
GROUP BY m.magasin_id, m.nom, m.region
ORDER BY rang;


-- 7.2 Introduction à OLAP : ROLLUP (année > trimestre > mois)
SELECT d.annee, d.trimestre, d.mois, SUM(f.chiffre_affaires) AS ca
FROM warehouse.fact_ventes f
JOIN warehouse.dim_date d ON f.date_key = d.date_key
GROUP BY ROLLUP(d.annee, d.trimestre, d.mois)
ORDER BY d.annee, d.trimestre, d.mois;
