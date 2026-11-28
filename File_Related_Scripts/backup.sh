#!/bin/bash

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RESET='\033[0m'

max_attempts=5

printf "\n\t${GREEN}Your current directory is: ${RESET}"
pwd

for (( attempt=1; attempt<=max_attempts; attempt++ )); do
    printf "\n\tAre you in the right directory? (y/n): "
    read -r response

    case "${response,,}" in
        y|yes)
            break
            ;;
        n|no)
            while true; do
                printf "\n\t${GREEN}Enter the path to the directory you want to go: ${RESET}"
                read -r directory_path

                if [[ "$directory_path" == "~" ]]; then
                    directory_path="$HOME"
                elif [[ "$directory_path" == "~/"* ]]; then
                    directory_path="$HOME/${directory_path:2}"
                fi

                if cd "$directory_path" 2>/dev/null; then
                    break 2
                else
                    printf "\n\t${RED}Error: Cannot access '%s'. Try again.\n${RESET}" "$directory_path" >&2
                fi
            done
            ;;
        *)
            printf "\n\t${RED}Error: Please enter a valid response (y/n).\n${RESET}" >&2
            ;;
    esac

    if (( attempt == max_attempts )); then
        printf "\n\t${RED}Error: Maximum attempts reached. Exiting the script.\n${RESET}" >&2
        exit 1
    fi
done

printf "\n\t${GREEN}Current directory is: ${RESET}"
pwd

printf "\n\t${GREEN}Listing files in the current directory: ${RESET}\n\n"
ls -l

for (( attempt=1; attempt<=max_attempts; attempt++ )); do
    printf "\n\t${BLUE}Enter name of the file or directory you want to backup: ${RESET}"
    read -r backup_target

    if [[ -e "$backup_target" && -r "$backup_target" ]]; then
        break
    else
        printf "\n\t${RED}Error: '%s' does not exist or is not readable. Try again.\n${RESET}" "$backup_target" >&2
    fi

    if (( attempt == max_attempts )); then
        printf "\n\t${RED}Error: Maximum attempts reached. Exiting the script.\n${RESET}" >&2
        exit 1
    fi
done

clean_target="${backup_target%/}"
[[ -z "$clean_target" ]] && clean_target="backup"
timestamp=$(date '+%Y-%m-%d_%H-%M-%S')
archive_name="${clean_target}-(${timestamp}).tar.gz"

tar -czf "$archive_name" "$clean_target"
printf "\n\t${GREEN}Backup created: %s\n${RESET}" "$archive_name"
