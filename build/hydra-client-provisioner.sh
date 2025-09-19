#!/usr/bin/env bash
set -uxo
echo "${HYDRA_VERSION}"
if [ ! -f /app/bin/hydra ]; then
  echo "Installing Hydra"
  curl -sSfL https://raw.githubusercontent.com/ory/meta/master/install.sh | bash -s -- -d -s -b /app/bin hydra "${HYDRA_VERSION}"
fi
echo "ORY_SDK_URL: $ORY_SDK_URL"
echo "KRATOS_ADMIN_URL: $KRATOS_ADMIN_URL"
# sdk url is http://hydra:4445 when running locally with docker-compose
pkce_client_file="/config/pkce-client-dev.json"
m2m_client_file="/config/m2m-client-dev.json"
# check if jq is installed
if ! command -v hydra &>/dev/null; then
  echo "🚨 Error: hydra not available. Is it in the path?"
  echo "Path: ${PATH}"
  exit 1
fi

# check if jq is installed
if ! command -v jq &>/dev/null; then
  echo "🚨 Error: jq is not installed. Please install jq to run this script."
  exit 1
fi

function idempotent_create_client() {
  client_file="$2"
  client_id="$1"
  exist_check_response=$(hydra get oauth2-client "${client_id}" --format json-pretty)
  # if response contains .error, the client does not exist
  if echo "$exist_check_response" | jq -e '.error' >/dev/null; then
    echo "Client ${client_id} does not exist, creating it."
    # Create the client
    hydra create oauth2-client --id "${client_id}" --file "${client_file}"
  else
    echo "Client ${client_id} already exists, updating it."
    # Update the client
    hydra update oauth2-client "${client_id}" --file "${client_file}"
  fi

}
idempotent_create_client "676e9e29-4b15-427d-8201-afbdfaf2240e" "$pkce_client_file"
idempotent_create_client "84fa9adc-2b87-4fd7-b151-4665ea56ae0c" "$m2m_client_file"
