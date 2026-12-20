#!/bin/sh
#
# Backup host with plakar, using a configuration file for remote repository,
# ignored directories and a list of what to backup.
# Can also be used to launch all others plakar commands, plakar repository
# passphrase will be taken from configuration file for easy use.
#

set -eu

usage() {
	echo "Usage: $0 <backup|cmd plakar_cmd>" >&2
	exit 1
}

backup() {
	set -- backup

	for e in ${plakar_ignores:-}; do
		set -- "$@" -ignore "$e"
	done

	for m in $(mount -t nullfs,devfs,fdescfs,tmpfs,linprocfs,msdosfs | awk '{ print $3 }'); do
		set -- "$@" -ignore "$m"
	done

	for d in $plakar_backup_dirs; do
		set -- "$@" "$d"
	done

	plakar at "$plakar_repository" "$@"
	plakar at "$plakar_repository" prune -days 7 -per-day 1 -apply
	plakar at "$plakar_repository" maintenance
}

config_dir="${PLAKAR_CONFIG_DIR:-/opt/config/plakar}"
config="${PLAKAR_CONFIG:-default}"
config_file="${config_dir}/${config}"

. "$config_file"

if [ -z "${plakar_passphrase:-}" ]; then
	echo "Missing 'plakar_passphrase' in configuration (${config_file})"
	exit 1
fi

if [ -z "${plakar_backup_dirs:-}" ]; then
	echo "Missing 'plakar_backup_dirs' in configuration (${config_file})"
	exit 1
fi

if [ -z "${plakar_repository:-}" ]; then
	echo "Missing 'plakar_repository' in configuration (${config_file})"
	exit 1
fi

export PLAKAR_PASSPHRASE="$plakar_passphrase"

if [ $# -lt 1 ]; then
	usage
elif [ "$1" = "backup" ]; then
	backup
elif [ "$1" = "cmd" ]; then
	shift
	plakar at "$plakar_repository" "$@"
else
	usage
fi
