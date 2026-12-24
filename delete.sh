#!/usr/bin/env bash
set -euo pipefail

# Load secrets from a separate file (recommended to keep credentials out of version control)
# Create a file named `secrets` in the same directory as this script with:
#   export USER="your_username"
#   export PAT="your_pat"
# The script will source it.
if [ -f "$(dirname "$0")/secrets" ]; then
  set -a
  . "$(dirname "$0")/secrets"
  set +a
fi

if [ -z "${USER:-}" ] || [ -z "${PAT:-}" ]; then
  echo "Error: USER and PAT must be set (create a 'secrets' file next to this script)." >&2
  exit 1
fi

# 1. Authenticate against the Docker Hub API v2
JWT=$(curl -s -X POST "https://hub.docker.com/v2/users/login/" \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"${USER}\",\"password\":\"${PAT}\"}" \
  | jq -r .token)

# 2. List repositories owned by the user
REPOS=$(curl -s -H "Authorization: JWT ${JWT}" \
  "https://hub.docker.com/v2/repositories/${USER}/?page_size=100" \
  | jq -r '.results[].name')

# 3. Delete each repository
for r in $REPOS; do
  echo "Deleting repo: ${r}"
  curl -s -X DELETE \
    -H "Authorization: JWT ${JWT}" \
    "https://hub.docker.com/v2/repositories/${USER}/${r}/"
done
