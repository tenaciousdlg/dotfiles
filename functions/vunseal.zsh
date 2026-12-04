# Unseal the homelab Vault (CT115) with the key held in 1Password.
#
# Vault reseals on every CT115 start and there is no auto-unseal (Community
# Edition offers only a cloud KMS or a second Vault). The single unseal key is
# the `unseal_key` field of the personal 1Password item `Vault` (Private), so
# this is one command and a Touch ID prompt. The key goes straight from `op`
# into the API request body and is never printed or put in shell history.
#
# Needs the 1Password app's CLI integration (Settings > Developer > Integrate
# with 1Password CLI) and VAULT_ADDR / VAULT_CACERT from .zshrc.
vunseal() {
  emulate -L zsh
  local item=${VUNSEAL_ITEM:-Vault} vault=${VUNSEAL_VAULT:-Private}

  # `vault status` exits 0 unsealed, 2 sealed, 1 on error.
  command vault status >/dev/null 2>&1
  case $? in
    0) print "vunseal: already unsealed"; return 0 ;;
    2) ;;
    *) print -u2 "vunseal: cannot reach Vault at $VAULT_ADDR"; return 1 ;;
  esac

  local key
  key=$(command op item get "$item" --vault "$vault" --fields label=unseal_key --reveal) || return 1
  print -rn -- "{\"key\":\"$key\"}" | command curl -sS --cacert "$VAULT_CACERT" \
    -X PUT --data @- "$VAULT_ADDR/v1/sys/unseal" -o /dev/null
  unset key

  command vault status >/dev/null 2>&1 && print "vunseal: unsealed" || { print -u2 "vunseal: still sealed"; return 1; }
}
