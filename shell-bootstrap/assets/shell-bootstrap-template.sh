#!/bin/bash
set -Eeuo pipefail

LOG_FILE=${LOG_FILE:-/var/log/bootstrap.log}
LOG_TAG=${LOG_TAG:-bootstrap}
mkdir -p -- "$(dirname -- "$LOG_FILE")"
touch -- "$LOG_FILE"
exec > >(tee -a "$LOG_FILE" | logger -t "$LOG_TAG" -s 2>/dev/console) 2>&1

step=initialization
_log() { local level=$1; shift; printf '%s %-5s [%s] %s\n' "$(date -Is)" "$level" "$step" "$*"; }
log() { _log INFO "$@"; }
log_error() { _log ERROR "$@" >&2; }
on_err() {
  local status=$1 line=$2
  trap - ERR
  log_error "failed (exit code: $status, line: $line)"
  exit "$status"
}
trap 'on_err "$?" "$LINENO"' ERR

step=IPA_credentials
log started
PASSWD=$(aws secretsmanager get-secret-value \
  --secret-id "${IPA_SECRET_ID:?Set IPA_SECRET_ID}" --region "${AWS_REGION:?Set AWS_REGION}" \
  --query SecretString --output text | jq -er '.passwd | select(type == "string" and length > 0)')
log completed

step=IPA_uninstall
log started
if sudo test -f /var/lib/ipa-client/sysrestore/sysrestore.state; then
  sudo ipa-client-install --uninstall --unattended
else
  log "IPA client state not found; skipping uninstall"
fi
log completed

step=IPA_install
log started
sudo ipa-client-install --unattended --domain "${IPA_DOMAIN:?Set IPA_DOMAIN}" \
  --server "${IPA_SERVER:?Set IPA_SERVER}" --mkhomedir --realm "${IPA_REALM:?Set IPA_REALM}" \
  --principal "${IPA_PRINCIPAL:?Set IPA_PRINCIPAL}" --password "$PASSWD"
unset PASSWD
log completed

step=faillock_configuration
log started
if sudo test -e /etc/security/faillock.conf && ! sudo test -e /etc/security/faillock.conf.original; then
  sudo cp -p -- /etc/security/faillock.conf /etc/security/faillock.conf.original
fi
sudo authselect enable-feature with-faillock
sudo tee /etc/security/faillock.conf >/dev/null <<'EOF'
deny=5
unlock_time=600
EOF
log completed
