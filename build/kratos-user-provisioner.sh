#!/usr/bin/env bash
set -uxo
echo "${KRATOS_VERSION}"
if [ ! -f /app/bin/kratos ]; then
  echo "Installing kratos"
  curl -sSfL https://raw.githubusercontent.com/ory/meta/master/install.sh | bash -s -- -d -s -b /app/bin kratos "${KRATOS_VERSION}"
fi
echo "ORY_SDK_URL: $ORY_SDK_URL"
echo "KRATOS_ADMIN_URL $KRATOS_ADMIN_URL"
# sdk url is http://hydra:4445 when running locally with docker-compose
# check if jq is installed
if ! command -v kratos &>/dev/null; then
  echo "🚨 Error: kratos not available. Is it in the path?"
  echo "Path: ${PATH}"
  exit 1
fi

# check if jq is installed
if ! command -v jq &>/dev/null; then
  echo "🚨 Error: jq is not installed. Please install jq to run this script."
  exit 1
fi

existing_identity_ids=$(kratos list identities --page-size 100 --format json-pretty | jq -r '.identities[] | .id')
identity_files=$(find /config -type f -name 'identity-*.json')
echo "Identity files:"
echo "$identity_files"
for identity_file in $identity_files; do
  identity_json=$(cat "$identity_file")
  identity_id=$(echo "$identity_json" | jq -Mr '.id')
  existing_id_count=$(echo "$existing_identity_ids" | grep -c "$identity_id")
  if [[ $existing_id_count -gt 0 ]]; then
    echo "Identity with ID \"$identity_id\" already exists (file: \"$identity_file\")."
  else
    echo "Importing identity from file: \"$identity_file\""
    kratos import identities "$identity_file"
  fi
done
