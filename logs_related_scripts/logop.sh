#!/bin/bash
set -euo pipefail

# logop.sh "created by burrito-33(github) at 2026-11-28 21:22:15"

RED='\033[0;31m'
GREEN='\033[0;32m'
RES='\033[0m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'
YELLOW='\033[1;33m'

max=5
j=1

started_with_sudo() {
    [ "$EUID" -eq 0 ] && [ -n "${SUDO_USER:-}" ]
}

has_journal_group() {
    local target_user="${SUDO_USER:-$(whoami)}"
    id -nG "$target_user" 2>/dev/null | grep -qw 'systemd-journal'
}

has_systemd_journal() {
    command -v journalctl >/dev/null 2>&1 && [ -d /run/systemd/system ]
}

gr_conf() {
    if ! has_systemd_journal; then
        printf "\t%bWarning: systemd-journal / journalctl not found. Falling back to text logs if available.%b\n" "${RED}" "${RES}"
        return 0
    fi

    if [ "$EUID" -eq 0 ] || started_with_sudo; then
        printf "\t%bAccess check passed: %brunning with root privileges (You may harm your system).%b\n" "${GREEN}" "${RED}" "${RES}"
    elif has_journal_group; then
        printf "\t%bAccess check passed: %buser is in systemd-journal group.%b\n" "${GREEN}" "${RED}" "${RES}"
    else
        printf "\t%bWarning: Not running with sudo and not in systemd-journal group.%b\n" "${RED}" "${RES}"
        printf "\t%bTip: %bConsider running with 'sudo' or adding your user to the 'systemd-journal' group.%b\n" "${YELLOW}" "${BLUE}" "${RES}"
    fi
}

fallback_text_logs() {
    local files=()
    local f
    for f in /var/log/syslog /var/log/messages; do
        [[ -r "$f" ]] && files+=("$f")
    done

    if (( ${#files[@]} == 0 )); then
        printf "\t%bNo readable text logs found (/var/log/syslog or /var/log/messages).%b\n" "${RED}" "${RES}" >&2
        return 0
    fi

    tail -n 50 -F "${files[@]}" 2>/dev/null || true
}

run_live_logs() {
    if ! has_systemd_journal; then
        printf "\t%bsystemd-journal not available; viewing text logs instead.%b\n" "${CYAN}" "${RES}"
        fallback_text_logs
        return 0
    fi

    if [ "$EUID" -eq 0 ] || started_with_sudo || has_journal_group; then
        journalctl -qf || true
    else
        printf "\t%bRunning without sudo and outside systemd-journal group (limited view).%b\n" "${RED}" "${RES}" >&2
        printf "\t%bRun with 'sudo %s' if you want full log access.%b\n\n" "${CYAN}" "$0" "${RES}" >&2
        journalctl -qf || true
    fi
}

follow_boot_logs() {
    if ! has_systemd_journal; then
        printf "\t%bsystemd-journal not available; showing recent text logs instead.%b\n" "${CYAN}" "${RES}"
        fallback_text_logs
        return 0
    fi

    if [ "$EUID" -ne 0 ] && ! started_with_sudo && ! has_journal_group; then
        printf "\t%bRunning without sudo and outside systemd-journal group (limited view).%b\n" "${RED}" "${RES}" >&2
        printf "\t%bRun with 'sudo %s' if you want full log access.%b\n\n" "${CYAN}" "$0" "${RES}" >&2
    fi

    local boot_choice
    read -r -p $'\n\tView (c)urrent boot (live) or (p)revious boot (static)? [c/p]: ' boot_choice
    case "${boot_choice,,}" in
        p|prev|previous)
            if ! journalctl --list-boots 2>/dev/null | grep -qE '^\s*-1\b'; then
                printf "\t%bNo previous boot logs found (persistent journal may be disabled).%b\n" "${RED}" "${RES}" >&2
                return 0
            fi
            journalctl -b -1 || true
            ;;
        c|curr|current|"")
            journalctl -qf -b || true
            ;;
        *)
            printf "\t%bInvalid boot option. Returning to submenu.%b\n" "${RED}" "${RES}"
            ;;
    esac
}

vifo() {
    local i sub_choice

    while true; do
        printf "\n\t%b1). Follow Logs (current or previous boot).%b\n" "${CYAN}" "${RES}"
        printf "\t%b2). View Live Logs.%b\n" "${BLUE}" "${RES}"
        printf "\t%b3). Return to main menu.%b\n" "${YELLOW:-$CYAN}" "${RES}"

        for ((i = 1; i <= 2; i++)); do
            read -r -p $'\n\tEnter your choice (1-3): ' sub_choice
            if [[ ! "$sub_choice" =~ ^[1-3]$ ]] && [[ ! "${sub_choice,,}" == "q" ]]; then
                if ((i == 1)); then
                    printf "\n\t%bInvalid choice. 1 attempt remaining.%b\n" "${RED}" "${RES}"
                else
                    printf "\n\t%bInvalid choice. Returning to main menu.%b\n" "${RED}" "${RES}"
                    return 0
                fi
                continue
            fi

            case "${sub_choice,,}" in
                1)
                    printf "\n\t%bYou selected Follow Logs.%b\n" "${PURPLE}" "${RES}"
                    follow_boot_logs
                    break
                    ;;
                2)
                    printf "\n\t%bYou selected View Live Logs.%b\n" "${PURPLE}" "${RES}"
                    run_live_logs
                    break
                    ;;
                3|q)
                    return 0
                    ;;
            esac
        done
    done
}
exco() {
    printf "\t${GREEN}Extracting & Correlating is not implemented yet.${RES}\n"
}

fise() {
    printf "\t${GREEN}Filtering & Searching is not implemented yet.${RES}\n"
}

roar() {
    printf "\t${GREEN}Rotating & Archiving is not implemented yet.${RES}\n"
}

prde() {
    printf "\t${GREEN}Pruning & Deleting is not implemented yet.${RES}\n"
}

bare() {
    printf "\t${GREEN}Backing up & Restoring is not implemented yet.${RES}\n"
}

agfo() {
    printf "\t${GREEN}Aggregating & Forwarding is not implemented yet.${RES}\n"
}

operations() {
    local selected="$1"
    case "$selected" in
        1)
            printf "\n\t${PURPLE}You selected Live viewing & Following.${RES}\n"
            vifo
            ;;
        2)
            printf "\n\t${PURPLE}You selected Extracting & Correlating.${RES}\n"
            exco
            ;;
        3)
            printf "\n\t${PURPLE}You selected Filtering & Searching.${RES}\n"
            fise
            ;;
        4)
            printf "\n\t${PURPLE}You selected Rotating & Archiving.${RES}\n"
            roar
            ;;
        5)
            printf "\n\t${PURPLE}You selected Pruning & Deleting.${RES}\n"
            prde
            ;;
        6)
            printf "\n\t${PURPLE}You selected Backing up & Restoring.${RES}\n"
            bare
            ;;
        7)
            printf "\n\t${PURPLE}You selected Aggregating & Forwarding.${RES}\n"
            agfo
            ;;
        8)
            printf "\n\t${RED}Exiting the script. Goodbye!${RES}\n"
            exit 0
            ;;
    esac
}

show_menu() {
    printf "\n\t${PURPLE}++ What log operation would you like to perform? ++${RES}\n"
    printf "\t${CYAN}1). Live viewing & Following.${RES}\n"
    printf "\t${BLUE}2). Extracting & Correlating.${RES}\n"
    printf "\t${CYAN}3). Filtering & Searching.${RES}\n"
    printf "\t${BLUE}4). Rotating & Archiving.${RES}\n"
    printf "\t${CYAN}5). Pruning & Deleting.${RES}\n"
    printf "\t${BLUE}6). Backing up & Restoring.${RES}\n"
    printf "\t${CYAN}7). Aggregating & Forwarding.${RES}\n"
    printf "\t${BLUE}8). Exiting.${RES}\n"
}

printf "\n\t${PURPLE}Welcome to the Log Operations Script!${RES}\n"
printf "\t${CYAN}This script provides various log operations for system administrators.${RES}\n"
printf "\t${GREEN}For this script to effectively work, you have to be a member of the systemd-journal group.${RES}\n"
gr_conf

input() {
    local choice
    while ((j <= max)); do
        show_menu
        read -r -p $'\n\tEnter your choice (1-8): ' choice
        if [[ ! "$choice" =~ ^[1-8]$ ]]; then
            printf "\n\t${RED}Invalid choice. Please enter a number between 1 and 8.${RES}\n"
            if ((j == max)); then
                printf "\n\t${RED}Maximum attempts reached. Exiting.${RES}\n"
                exit 1
            fi
            j=$((j + 1))
            continue
        fi

        j=1
        operations "$choice"
    done
}

input
