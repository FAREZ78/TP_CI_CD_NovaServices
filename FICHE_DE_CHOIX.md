# Fiche de choix du binôme — Étape 1 du TP

## Application et besoin métier

| Champ | Réponse |
|---|---|
| **Nom** | API de tickets informatiques **NovaServices** |
| **Usage** | Application interne du service informatique : les collaborateurs déclarent des incidents et des demandes ; les techniciens suivent les tickets (titre, description, priorité, statut). |
| **Fonctionnalité à modifier (V2, étape 13)** | Ajout du champ **priorité** obligatoire à la création d'un ticket (`basse` / `moyenne` / `haute`), avec validation et valeur par défaut `moyenne`. Voir `PATCH-V2.md`. |

## Source du projet

| Champ | Réponse |
|---|---|
| **URL du dépôt / modèle** | Modèle fourni par le formateur (squelette Flask + pytest), repris dans ce dépôt : `app.py`, `tests/test_app.py`, `requirements.txt`, `Dockerfile`, `.github/workflows/ci-cd.yml`, `deploy.sh`. |

## Exécution

| Champ | Réponse |
|---|---|
| **Commande de lancement** | `python app.py` (dans un venv activé, après `python -m pip install -r requirements.txt`) |
| **Port interne** | **8000** (configurable via la variable d'environnement `PORT`) |

## Validation — trois comportements à tester

| # | Comportement | Test |
|---|---|---|
| 1 | `GET /health` répond **200** avec `{"status": "ok"}` | `test_health_repond_200` |
| 2 | La route métier `GET /tickets` renvoie une liste de tickets avec `id`, `titre`, `priorite`, `statut` | `test_route_metier_renvoie_les_tickets` |
| 3 | Une URL inconnue (ex. `GET /route-qui-nexiste-pas`) répond **404** | `test_url_inconnue_repond_404` |

## Identification

| Champ | Réponse |
|---|---|
| **Version / commit à afficher** | `GET /version` renvoie `{"application": "novaservices-tickets", "version": "1.0.0", "commit": <GIT_COMMIT>}`. En CI/CD, le commit Git est injecté au build (`--build-arg GIT_COMMIT=$GITHUB_SHA`) et au déploiement (`-e GIT_COMMIT=<sha>`). |
