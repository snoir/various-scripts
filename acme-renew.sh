#!/bin/sh
#
# Let's encrypt renew with lego and OVH as DNS provider
#

set -e

ovh_api_config_file="${API_CONFIG_FILE:-/opt/config/acme/ovh_api}"
acme_config_file="${ACME_CONFIG_FILE:-/opt/config/acme/config}"
required_config="email consumer_key application_key application_secret endpoint"
acme_path="/usr/local/etc/acme/"

. $ovh_api_config_file
. $acme_config_file

for i in $required_config; do
	eval "c=\$$i"
	if [ -z ${c} ]; then
		echo "Missing '${i}' in configuration (${ovh_api_config_file})"
		exit 1
	fi
done

set -u

for domain in $domains; do
	OVH_CONSUMER_KEY=$consumer_key \
	OVH_APPLICATION_KEY=$application_key \
	OVH_APPLICATION_SECRET=$application_secret \
	OVH_ENDPOINT=$endpoint \
	lego run --pem --email="${email}" -d "$domain" --dns ovh \
		--path=$acme_path -a \
		--deploy-hook=/opt/scripts/acme-renew-hook.sh
done
