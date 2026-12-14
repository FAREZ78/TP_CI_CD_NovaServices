# TP CI/CD — API de tickets NovaServices

Projet réalisé pour le **TP CI/CD EPSI Paris / B4 Commun Infra / 2026-2027**
(« Du choix de l'application au déploiement », 3 h). Référentiel : Python + Flask + pytest,
Git + GitHub + GitHub Actions, Docker + GHCR, VM Ubuntu en préproduction.

## Arborescence

```
TP_CI_CD_NovaServices/
├── app.py                          Application Flask : /health, /version, /tickets (V1)
├── tests/test_app.py               Tests pytest (etape 5) : disponibilite, metier, 404
├── requirements.txt                Dependances (flask)
├── Dockerfile                      Image de conteneur (etape 9), ecoute sur 0.0.0.0
├── .github/workflows/ci-cd.yml     Pipeline CI/CD (etapes 7, 10, 12)
├── deploy.sh                       Deploiement + rollback sur la VM (etapes 12-13)
├── FICHE_DE_CHOIX.md               Fiche de choix du binome (etape 1) — completee
├── PATCH-V2.md                     Patch exact de la V2 pour l'etape 13
└── README.md
```

## Correspondance étapes du TP → livrables

| Étape du TP | Où c'est réalisé | Statut |
|---|---|---|
| 1. Choisir l'application | `FICHE_DE_CHOIX.md` (NovaServices, tickets IT) | Fait |
| 2. Vérifier l'environnement | commandes `git/python/docker --version` (à exécuter sur le poste) | À faire en séance |
| 3. Récupérer/organiser le projet | ce dépôt ; branche `feature/version-api` puis `feature/priorite-obligatoire` (V2) | Fait |
| 4. Exécuter localement | `python -m venv .venv` + `pip install -r requirements.txt` + `python app.py` | Fait (code) |
| 5. Écrire les tests | `tests/test_app.py` — 7 tests dont les 3 requis | Fait |
| 6. Publier + pull request | commandes Git dans « Mise en route » ci-dessous | À faire en séance |
| 7. GitHub Actions (tests) | job `test` de `.github/workflows/ci-cd.yml` | Fait |
| 8. Provoquer un échec | pousser une régression → pipeline rouge → correction → vert ; protection de `main` avec contrôles requis | À faire en séance |
| 9. Construire/tester le conteneur | `Dockerfile` + job `build` (contrôle `/health` avec délai max) | Fait |
| 10. Publier dans GHCR | job `publish` (permissions `packages: write`, tags commit + latest, digest conservé, main uniquement) | Fait |
| 11. Cible de déploiement | secrets `SSH_HOST`, `SSH_USER`, `SSH_PORT`, `SSH_PRIVATE_KEY`, `SSH_KNOWN_HOSTS` | À configurer sur GitHub |
| 12. Déploiement auto | job `deploy` + `deploy.sh` (image par digest, contrôle `/version` = commit) | Fait |
| 13. V2 + rollback | `PATCH-V2.md` + fonction `rollback` de `deploy.sh` | Fait (code) |

## Mise en route (étapes 2 à 4)

```bash
git clone URL_DU_DEPOT
cd TP_CI_CD_NovaServices

python -m venv .venv
# Windows PowerShell : .venv\Scripts\Activate.ps1
# Linux/macOS : source .venv/bin/activate
python -m pip install -r requirements.txt
python -m pip install pytest

python -m pytest -q          # etape 5 : tous les tests doivent passer
python app.py                # etape 4 : ecoute sur http://localhost:8000

curl http://localhost:8000/health     # {"status":"ok"}
curl http://localhost:8000/version    # version + commit
curl http://localhost:8000/tickets    # liste des tickets
```

## Mise en route Git (étapes 6 et 8)

```bash
git switch -c feature/version-api
git add app.py tests/test_app.py
git commit -m "Ajoute les tests de l'application"
git push -u origin feature/version-api
# Ouvrir la pull request vers main, faire relire par le binome, observer la CI
```

Étape 8 : introduire volontairement une régression (ex. renvoyer 500 sur `/health`),
pousser, constater le pipeline rouge et le message du test, corriger, pousser, vérifier
le retour au vert. Configurer ensuite **Settings → Branches → Branch protection** sur
`main` avec le job `test` en contrôle requis.

## Secrets GitHub à renseigner (étapes 11-12)

| Secret | Contenu |
|---|---|
| `SSH_HOST` | IP ou nom DNS de la VM du binôme |
| `SSH_USER` | utilisateur de déploiement sur la VM |
| `SSH_PORT` | port SSH (22 par défaut) |
| `SSH_PRIVATE_KEY` | clé privée de déploiement — **jamais dans Git** |
| `SSH_KNOWN_HOSTS` | empreinte de la VM, fournie et vérifiée par le formateur |

Sur la VM : Docker installé, utilisateur dans le groupe `docker`, accès en lecture au
package GHCR (image publique ou `docker login ghcr.io`).

## Preuves à conserver pour le rendu (voir « À rendre » du TP)

- Fiche de choix complétée → `FICHE_DE_CHOIX.md`
- Dépôt avec branches, commits et pull request (URL à coller ici : …)
- Exécution des tests en vert (lien de run Actions : …)
- Preuve d'un pipeline rouge puis vert (liens : …)
- Image et digest publiés dans GHCR (digest : …)
- Application sur la VM : `curl http://VM:8080/version` (capture : …)
- Preuve du rollback (journal du job `deploy` : …)

## Références (celles du TP)

- GitHub Actions — construire et tester une application Python :
  https://docs.github.com/en/actions/tutorials/build-and-test-code/python
- GitHub Actions — publier des images Docker :
  https://docs.github.com/en/actions/tutorials/publish-packages/publish-docker-images
- GHCR — authentification et visibilité :
  https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry
- Protection des branches et contrôles requis :
  https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository
