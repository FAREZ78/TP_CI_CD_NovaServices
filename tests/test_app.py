"""
Tests pytest de l'API de tickets NovaServices.

Correspondent a l'etape 5 du TP : au moins trois tests verifiant le
comportement (pas seulement l'existence des fonctions) :
  1. Disponibilite   : GET /health repond 200
  2. Fonction metier : la route /tickets renvoie le type et les donnees attendus
  3. Route inexistante : une URL inconnue repond 404
"""

import sys
from pathlib import Path

import pytest

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from app import app  # noqa: E402


@pytest.fixture()
def client():
    app.config["TESTING"] = True
    with app.test_client() as client:
        yield client


def test_health_repond_200(client):
    """Disponibilite : GET /health repond avec le statut 200."""
    reponse = client.get("/health")
    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["status"] == "ok"


def test_version_indique_la_version(client):
    """Identification : GET /version renvoie une version exploitable."""
    reponse = client.get("/version")
    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert corps["version"]
    assert corps["application"] == "novaservices-tickets"


def test_route_metier_renvoie_les_tickets(client):
    """Fonction metier : la route renvoie le type et les donnees attendus."""
    reponse = client.get("/tickets")
    assert reponse.status_code == 200
    corps = reponse.get_json()
    assert isinstance(corps["tickets"], list)
    assert corps["total"] == len(corps["tickets"])
    assert corps["total"] >= 1
    premier = corps["tickets"][0]
    for champ in ("id", "titre", "priorite", "statut"):
        assert champ in premier


def test_creation_ticket_metier(client):
    """Fonction metier : la creation d'un ticket renvoie 201 et le ticket."""
    reponse = client.post(
        "/tickets",
        json={"titre": "Test automatique", "priorite": "haute"},
    )
    assert reponse.status_code == 201
    corps = reponse.get_json()
    assert corps["id"].startswith("T-")
    assert corps["statut"] == "ouvert"


def test_creation_sans_titre_rejetee(client):
    """Validation : un ticket sans titre est refuse (400)."""
    reponse = client.post("/tickets", json={"description": "sans titre"})
    assert reponse.status_code == 400


def test_ticket_inconnu_repond_404(client):
    """Route metier : un identifiant inconnu repond avec le statut 404."""
    reponse = client.get("/tickets/T-999")
    assert reponse.status_code == 404
    assert "introuvable" in reponse.get_json()["erreur"]


def test_url_inconnue_repond_404(client):
    """Route inexistante : une URL inconnue repond avec le statut 404."""
    reponse = client.get("/route-qui-nexiste-pas")
    assert reponse.status_code == 404
