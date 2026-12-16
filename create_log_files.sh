#!/bin/bash

set -euo pipefail

log_dir="/var/log/SysAdmin-Logs"

log_files=("updates.log" "installs.logs" "removals.log"
           "users.log" "software.log" "services.log"
           "firewall.log" "security.log" "network.log" "backups.log")

function validate_root() {
    if [[ $EUID -ne 0 ]]; then
        echo "This script must run as root" >&2
        exit 1
    fi
}

function validate_path() {
        local dir="$1"
        if [[ ! -d "$dir" ]]; then
            echo "Path $dir does not exist"
            echo "Creating path: $dir"
                if ! mkdir -p "$dir" ; then
                    echo "ERROR: Unable to create '$dir'" >&2
                    exit 1
                fi
        fi
}

function validate_files() {
        local dir="$1"
        shift
        local -a files=("$@")
        for i in "${files[@]}"; do
            if [[ ! -e "$dir/$i" ]]; then
                echo "File $i does not exist"
                echo "Creating file $i"
                if ! touch "$dir/$i"; then
                        echo "ERROR: Unable to create $dir/$i" >&2
                        exit 1
                fi
            fi
        done
}

function path_permissions() {   
        local dir="$1"
        if ! chgrp -R wheel "$dir"; then
                echo "ERROR: Unable to change group $dir" >&2
                exit 1
        fi
}

function file_permissions(){
        local dir="$1"
        shift
        local -a files=("$@")
        for i in "${files[@]}"; do
                if ! chgrp wheel "$dir/$i"; then
                        echo "ERROR: Unable to change group '$dir/$i'" >&2
                        exit 1
                fi
        done
}

function main() {
    validate_root
    validate_path "$log_dir"
    validate_files "$log_dir" "${log_files[@]}"
    path_permissions "$log_dir"
    file_permissions "$log_dir" "${log_files[@]}"
}

main "$@"



