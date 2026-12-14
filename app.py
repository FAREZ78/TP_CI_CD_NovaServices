"""
API de tickets NovaServices - TP CI/CD EPSI Paris B4 (2026-2027)

Routes :
  GET  /health          -> controle de disponibilite (pipeline et deploiement)
  GET  /version         -> identification de la version livree
  GET  /tickets         -> liste des tickets (route metier)
  POST /tickets         -> creation d'un ticket
  GET  /tickets/<id>    -> detail d'un ticket

Le port d'ecoute est configurable via la variable d'environnement PORT
(dans le conteneur, l'application ecoute sur 0.0.0.0).
"""

import os
import uuid

from flask import Flask, jsonify, request

APP_VERSION = "1.0.0"

app = Flask(__name__)

# Donnees fictives en memoire (perimetre court, comme prevu par le TP)
TICKETS = {
    "T-001": {
        "id": "T-001",
        "titre": "Imprimante hors service - etage 2",
        "description": "L'imprimante du 2e etage n'imprime plus depuis ce matin.",
        "priorite": "haute",
        "statut": "ouvert",
    },
    "T-002": {
        "id": "T-002",
        "titre": "Acces VPN refuse",
        "description": "Un collaborateur ne parvient plus a se connecter au VPN.",
        "priorite": "moyenne",
        "statut": "en cours",
    },
    "T-003": {
        "id": "T-003",
        "titre": "Demande de nouveau materiel",
        "description": "Demande d'un second ecran pour le poste de travail.",
        "priorite": "basse",
        "statut": "ouvert",
    },
}


@app.route("/health", methods=["GET"])
def health():
    """Controle de disponibilite : doit repondre 200 tant que le service vit."""
    # REGRESSION VOLONTAIRE (etape 8 du TP) : le service est casse
    return jsonify({"status": "erreur interne"}), 500


@app.route("/version", methods=["GET"])
def version():
    """Identification : la version executee doit correspondre au commit fusionne."""
    commit = os.environ.get("GIT_COMMIT", "local-dev")
    return jsonify({"application": "novaservices-tickets", "version": APP_VERSION, "commit": commit}), 200


@app.route("/tickets", methods=["GET"])
def list_tickets():
    """Route metier : liste de tous les tickets."""
    return jsonify({"tickets": list(TICKETS.values()), "total": len(TICKETS)}), 200


@app.route("/tickets", methods=["POST"])
def create_ticket():
    """Route metier : creation d'un ticket avec titre et priorite obligatoires."""
    payload = request.get_json(silent=True)
    if not isinstance(payload, dict):
        return jsonify({"erreur": "corps JSON attendu"}), 400
    titre = payload.get("titre")
    if not titre or not str(titre).strip():
        return jsonify({"erreur": "le champ 'titre' est obligatoire"}), 400
    priorite = payload.get("priorite", "moyenne")
    if priorite not in ("basse", "moyenne", "haute"):
        return jsonify({"erreur": "priorite invalide (basse, moyenne, haute)"}), 400

    ticket_id = "T-" + uuid.uuid4().hex[:6].upper()
    ticket = {
        "id": ticket_id,
        "titre": str(titre).strip(),
        "description": str(payload.get("description", "")).strip(),
        "priorite": priorite,
        "statut": "ouvert",
    }
    TICKETS[ticket_id] = ticket
    return jsonify(ticket), 201


@app.route("/tickets/<ticket_id>", methods=["GET"])
def get_ticket(ticket_id):
    """Route metier : detail d'un ticket, 404 si inconnu."""
    ticket = TICKETS.get(ticket_id)
    if ticket is None:
        return jsonify({"erreur": f"ticket {ticket_id} introuvable"}), 404
    return jsonify(ticket), 200


if __name__ == "__main__":
    port = int(os.environ.get("PORT", "8000"))
    # 0.0.0.0 obligatoire dans le conteneur (exigence de l'etape 9 du TP)
    app.run(host="0.0.0.0", port=port)
