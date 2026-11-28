#!/bin/bash
set -euo pipefail
ls -l

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'

max=4
name=""

for (( i=1; i<=max; i++ )); do
    printf "\n\tEnter file name: "
    read -r name

    if [[ -n "$name" && -e "$name" ]]; then
        break
    fi

    printf "\n\t${RED}File does not exist. Try again.%s${RESET}\n" "" >&2

    if (( i == max )); then
        printf "\n\t${RED}Maximum attempts reached. Exiting.%s${RESET}\n" "" >&2
        exit 1
    fi
done

printf "\n\t${GREEN}(4-read)+(2-write)+(1-exec) = 7${RESET}\n"
printf "\tuser:group:other = 777\n"

permission=""
for (( i=1; i<=max; i++ )); do
    printf "\n\t${BLUE}Enter permissions [i.e 777]: ${RESET}"
    read -r permission

    if [[ "$permission" =~ ^[0-7]{3,4}$ ]]; then
        break
    fi

    printf "\n\t${RED}Invalid permission format. Try again.%s${RESET}\n" "" >&2

    if (( i == max )); then
        printf "\n\t${RED}Maximum attempts reached. Exiting.%s${RESET}\n" "" >&2
        exit 1
    fi
done

if chmod "$permission" "$name"; then
    printf "\n\t${GREEN}++++++++++ CHANGES MADE FOR %s ++++++++++${RESET}\n\n" "$name"
    ls -l
else
    printf "\n\t${RED}Failed to change permissions for '%s'.%s${RESET}\n" "$name" "" >&2
    exit 1
fi
