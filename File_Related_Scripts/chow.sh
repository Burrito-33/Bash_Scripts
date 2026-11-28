#!/bin/bash
set -euo pipefail
RED='\e[31m'
RESET='\e[0m'

printf "\n\t${RED}Requires root privileges.${RESET}\n\n"

ls -l

printf "\nEnter name of File:"
read -r name
if [[ -z "$name" ]]; then
    printf "\n${RED}Error: Field is required.${RESET}\n"
    exit 1
    elif [[ ! -e "$name" ]]; then
    printf "\n${RED}Error: File '$name' does not exist.${RESET}\n"
    exit 1
fi

printf "\nEnter user [i.e john] :"
read -r owner
if [[ ! "$owner" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    printf "\n${RED}Error: Invalid user name.${RESET}\n"
    exit 1
    elif ! id -u "$owner" >/dev/null 2>&1; then
    printf "\n${RED}Error: User '$owner' does not exist.${RESET}\n"
    exit 1
fi

printf "\nEnter group [i.e sudo] :"
read -r group

if [[ ! "$group" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    printf "\n${RED}Error: Invalid group name.${RESET}\n"
    exit 1
    elif ! getent group "$group" >/dev/null 2>&1; then
    printf "\n${RED}Error: Group '$group' does not exist.${RESET}\n"
    exit 1
fi

if chown "$owner":"$group" "$name"; then
    printf "\n\n++++++++++ CHANGES MADE FOR $name ++++++++++\n\n"
    ls -l
else
    printf "\n Operation not permitted, You don't have root privilages\n"
fi
