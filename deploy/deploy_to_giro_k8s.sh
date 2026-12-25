#!/usr/bin/env bash
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
REMOTE_HOST=${REMOTE_HOST:-giro-k8s}
REVISION=$(git -C "$ROOT" rev-parse --short=12 HEAD)
IMAGE="localhost/rickroll:${REVISION}-$(date -u +%Y%m%d%H%M%S)"
ARCHIVE=$(mktemp /tmp/rickroll-image-XXXXXX.tar)
RENDERED=$(mktemp /tmp/rickroll-k8s-XXXXXX.yaml)
LIVE_BODY=$(mktemp /tmp/rickroll-live-XXXXXX.html)
LIVE_HEADERS=$(mktemp /tmp/rickroll-headers-XXXXXX.txt)
cleanup() { rm -f "$ARCHIVE" "$RENDERED" "$LIVE_BODY" "$LIVE_HEADERS"; }
trap cleanup EXIT

[[ -z $(git -C "$ROOT" status --porcelain --untracked-files=all) ]] || {
  echo "FATAL: repository must be clean before deployment" >&2
  exit 1
}

python3 -m unittest discover -s "$ROOT/tests" -v
buildah bud --format docker -t "$IMAGE" "$ROOT"
buildah push "$IMAGE" "docker-archive:$ARCHIVE"
python3 - "$ROOT/deploy/k8s.yaml" "$RENDERED" "$IMAGE" <<'PY'
import sys
from pathlib import Path
source, target, image = sys.argv[1:]
text = Path(source).read_text().replace("IMAGE_PLACEHOLDER", image)
if "IMAGE_PLACEHOLDER" in text or ":latest" in text:
    raise SystemExit("mutable or unresolved image reference")
Path(target).write_text(text)
PY

ssh "$REMOTE_HOST" 'microk8s status --wait-ready >/dev/null'
ssh "$REMOTE_HOST" 'microk8s images import >/dev/null' < "$ARCHIVE"
ssh "$REMOTE_HOST" 'microk8s kubectl apply -f -' < "$RENDERED"
if ! ssh "$REMOTE_HOST" 'microk8s kubectl -n rickroll rollout status deployment/rickroll --timeout=240s'; then
  ssh "$REMOTE_HOST" 'microk8s kubectl -n rickroll rollout undo deployment/rickroll; microk8s kubectl -n rickroll rollout status deployment/rickroll --timeout=240s' || true
  exit 1
fi
ssh "$REMOTE_HOST" 'microk8s kubectl -n rickroll get pods,svc,ingress -o wide'

BASE_URL=https://cloud.tomgiro.com/rickroll
[[ $(curl -sS -o "$LIVE_BODY" -w '%{http_code}' "$BASE_URL/") == 200 ]]
grep -q 'Accept your fate' "$LIVE_BODY"
[[ $(curl -sS -o /dev/null -w '%{http_code}' "$BASE_URL/styles.css") == 200 ]]
[[ $(curl -sS -o /dev/null -w '%{http_code}' -X POST "$BASE_URL/") == 403 ]]
curl -sSI -o "$LIVE_HEADERS" "$BASE_URL/"
grep -qi '^content-security-policy:' "$LIVE_HEADERS"

echo "Deployed $IMAGE and verified $BASE_URL/"
