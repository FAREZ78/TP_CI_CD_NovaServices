# Etape 9 du TP : image de base legere et versionnee, dependances, copie du code,
# commande de demarrage. L'application ecoute sur 0.0.0.0 dans le conteneur.
FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8000

WORKDIR /app

# Dependances d'abord : profite du cache de construction Docker
COPY requirements.txt .
RUN python -m pip install --no-cache-dir -r requirements.txt

# Code de l'application
COPY app.py .

# Utilisateur non privilegie
RUN useradd --create-home appuser
USER appuser

EXPOSE 8000

# Le commit est injecte au moment du build dans le workflow (build-args)
ARG GIT_COMMIT=local-dev
ENV GIT_COMMIT=${GIT_COMMIT}

CMD ["python", "app.py"]
