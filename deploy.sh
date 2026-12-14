#!/usr/bin/env bash
# =============================================================================
# TP CI/CD EPSI - deploy.sh (etapes 12 et 13)
# S'execute SUR la VM de preproduction (Ubuntu + Docker).
#
# Usage : bash deploy.sh <image> <digest> <git_sha> <nom_conteneur> <port_hote> <port_conteneur>
#
# Comportement :
#   1. Recupere l'image validee par son DIGEST (jamais un tag flottant)
#   2. Conserve le digest de la version actuellement fonctionnelle (rollback)
#   3. Demarre la nouvelle version (sans reconstruire le code sur la VM)
#   4. Attend /health avec un delai maximal ; verifie /version = commit attendu
#   5. En cas d'echec : diagnostic + retour a l'image precedente automatique
# =============================================================================

log() { echo "[deploy] $*"; }

# -----------------------------------------------------------------------------
# Rollback (etape 13) : redeployer le digest de la version precedente
# -----------------------------------------------------------------------------
rollback() {
  log "ROLLBACK : retour a la version precedente"
  if [ ! -f "${PREVIOUS_DIGEST_FILE}" ]; then
    log "Aucun digest precedent connu : le conteneur en echec est laisse pour diagnostic"
    return 1
  fi
  PREV="$(cat "${PREVIOUS_DIGEST_FILE}")"
  docker rm -f "${CONTENEUR}" 2>/dev/null || true
  docker run -d \
    --name "${CONTENEUR}" \
    --restart unless-stopped \
    -p "${PORT_HOTE}:${PORT_CONTENEUR}" \
    "${IMAGE}@${PREV}" || { log "Rollback impossible"; return 1; }

  for i in $(seq 1 "${HEALTH_TIMEOUT_S}"); do
    if curl -fsS "http://localhost:${PORT_HOTE}/health" > /dev/null 2>&1; then
      log "Rollback termine : service retabli sur ${PREV}"
      curl -fsS "http://localhost:${PORT_HOTE}/version" || true
      return 0
    fi
    sleep 1
  done
  log "Rollback effectue mais /health ne repond toujours pas"
  return 1
}

set -u

IMAGE="${1:?usage: deploy.sh <image> <digest> <git_sha> <conteneur> <port_hote> <port_conteneur>}"
DIGEST="${2:?digest manquant}"
GIT_SHA="${3:?git sha manquant}"
CONTENEUR="${4:?nom de conteneur manquant}"
PORT_HOTE="${5:?port hote manquant}"
PORT_CONTENEUR="${6:?port conteneur manquant}"

STATE_DIR="/opt/novaservices"
PREVIOUS_DIGEST_FILE="${STATE_DIR}/previous_digest"
HEALTH_TIMEOUT_S=30
ROLLOUT_TIMEOUT_S=60

mkdir -p "${STATE_DIR}"

# -----------------------------------------------------------------------------
# 1. Recuperer l'image validee par son digest
# -----------------------------------------------------------------------------
log "Recuperation de l'image ${IMAGE}@${DIGEST}"
if ! docker pull "${IMAGE}@${DIGEST}"; then
  log "ECHEC : impossible de telecharger l'image (droits du registre ?)"
  exit 1
fi

# -----------------------------------------------------------------------------
# 2. Conserver la version actuellement fonctionnelle (point de retour arriere)
# -----------------------------------------------------------------------------
if docker inspect "${CONTENEUR}" > /dev/null 2>&1 && [ -f "${PREVIOUS_DIGEST_FILE}" ]; then
  log "Version fonctionnelle actuelle conservee : $(cat "${PREVIOUS_DIGEST_FILE}")"
fi

# -----------------------------------------------------------------------------
# 3. Remplacer le conteneur (sans reconstruire le code sur la VM)
# -----------------------------------------------------------------------------
docker rm -f "${CONTENEUR}" 2>/dev/null || true
log "Demarrage du conteneur ${CONTENEUR} (port hote ${PORT_HOTE} -> conteneur ${PORT_CONTENEUR})"
docker run -d \
  --name "${CONTENEUR}" \
  --restart unless-stopped \
  -p "${PORT_HOTE}:${PORT_CONTENEUR}" \
  -e GIT_COMMIT="${GIT_SHA}" \
  -e PORT="${PORT_CONTENEUR}" \
  "${IMAGE}@${DIGEST}"

# -----------------------------------------------------------------------------
# 4. Attendre le demarrage et controler /health (delai maximal)
# -----------------------------------------------------------------------------
log "Attente du service (max ${ROLLOUT_TIMEOUT_S}s)"
HEALTH_OK=0
for i in $(seq 1 "${ROLLOUT_TIMEOUT_S}"); do
  if curl -fsS "http://localhost:${PORT_HOTE}/health" > /dev/null 2>&1; then
    HEALTH_OK=1
    log "/health repond apres ${i}s"
    break
  fi
  sleep 1
done

if [ "${HEALTH_OK}" -ne 1 ]; then
  log "ECHEC : /health ne repond pas"
  echo "----- docker logs (diagnostic) -----"
  docker logs "${CONTENEUR}" 2>&1 | tail -30 || true
  rollback
  exit 1
fi

# -----------------------------------------------------------------------------
# 5. Verification : la version executee doit correspondre au commit fusionne
# -----------------------------------------------------------------------------
VERSION_JSON="$(curl -fsS "http://localhost:${PORT_HOTE}/version" 2>/dev/null || true)"
log "Version executee : ${VERSION_JSON}"
if ! echo "${VERSION_JSON}" | grep -q "${GIT_SHA}"; then
  log "ECHEC : la version executee ne correspond pas au commit ${GIT_SHA}"
  rollback
  exit 1
fi

# -----------------------------------------------------------------------------
# Succes : enregistrer le digest courant comme point de retour arriere
# -----------------------------------------------------------------------------
echo "${DIGEST}" > "${PREVIOUS_DIGEST_FILE}"
log "SUCCES : ${CONTENEUR} execute ${IMAGE}@${DIGEST} (commit ${GIT_SHA})"
exit 0
