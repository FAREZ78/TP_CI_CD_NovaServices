# Patch V2 — Étape 13 du TP : « Livrer V2 et revenir à une version fonctionnelle »

Ce fichier décrit **la seule modification** à appliquer pour livrer la V2 depuis une
nouvelle branche, comme demandé à l'étape 13 :

```
git switch main
git switch -c feature/priorite-obligatoire
```

## Modification dans `app.py` (V1 -> V2)

1. Dans l'en-tête du fichier, passer la version :

```python
APP_VERSION = "2.0.0"   # etait : "1.0.0"
```

2. Dans `create_ticket()`, rendre la priorité **obligatoire** (plus de valeur par défaut)
   et rejeter les valeurs invalides :

```python
    # AVANT (V1) :
    # priorite = payload.get("priorite", "moyenne")
    # if priorite not in ("basse", "moyenne", "haute"):
    #     return jsonify({"erreur": "priorite invalide (basse, moyenne, haute)"}), 400

    # APRES (V2) :
    priorite = payload.get("priorite")
    if priorite not in ("basse", "moyenne", "haute"):
        return jsonify({"erreur": "le champ 'priorite' est obligatoire (basse, moyenne, haute)"}), 400
```

## Test V2 à ajouter dans `tests/test_app.py`

```python
def test_v2_priorite_obligatoire(client):
    """V2 : un ticket sans priorite est refuse (400)."""
    reponse = client.post("/tickets", json={"titre": "Sans priorite"})
    assert reponse.status_code == 400
    assert "priorite" in reponse.get_json()["erreur"]
```

## Déroulé de l'étape 13 avec ce patch

1. Appliquer le patch sur `feature/priorite-obligatoire`, pousser, ouvrir la pull request
   -> le pipeline exécute tests + construction, **sans publication ni déploiement**.
2. Fusionner dans `main` -> publication GHCR puis déploiement ; vérifier sur la VM que
   `GET /version` renvoie `"version": "2.0.0"` et le nouveau commit.
3. Simuler l'échec : au choix, casser la route `/health` dans la branche suivante, ou sur
   la VM arrêter le service / saturer le port ; le job de déploiement échoue
   (diagnostic dans `docker logs`, visible dans les journaux du job).
4. Rollback : `deploy.sh` redéploie automatiquement le digest précédent conservé dans
   `/opt/novaservices/previous_digest` ; vérifier ensuite `GET /health` (200) et
   `GET /version` (retour sur le commit précédent).
