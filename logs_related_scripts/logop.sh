#!/bin/bash
set -euo pipefail

# logop.sh "created by burrito-33(github) at 2026-11-28 21:22:15"

RED='\033[0;31m'
GREEN='\033[0;32m'
RES='\033[0m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
PURPLE='\033[0;35m'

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
    command -v journalctl >/dev/null 2>&1 || \
        [ -d /var/log/journal ] || \
        [ -d /run/log/journal ]
}

gr_conf() {
    if ! has_systemd_journal; then
        printf "\t${RED}Warning: systemd-journal / journalctl not found. Falling back to text logs if available.${RES}\n"
        return 0
    fi

    if started_with_sudo || has_journal_group; then
        printf "\t${GREEN}Access check passed: privileged or systemd-journal access available.${RES}\n"
    else
        printf "\t${RED}Warning: Not running with sudo and not in systemd-journal group.${RES}\n"
    fi
}

fallback_text_logs() {
    tail -n 50 -F /var/log/syslog /var/log/messages 2>/dev/null || true
}

run_live_logs() {
    if ! has_systemd_journal; then
        printf "\t${CYAN}systemd-journal not available; viewing text logs instead.${RES}\n"
        fallback_text_logs
        return 0
    fi

    if started_with_sudo || has_journal_group; then
        journalctl -qf || true
    else
        printf "\t${RED}Running without sudo and outside systemd-journal group (limited view).${RES}\n" >&2
        printf "\t${CYAN}Run with 'sudo %s' if you want full log access.${RES}\n" "$0" >&2
        journalctl -qf || true
    fi
}

follow_boot_logs() {
    if ! has_systemd_journal; then
        printf "\t${CYAN}systemd-journal not available; showing recent text logs instead.${RES}\n"
        fallback_text_logs
        return 0
    fi

    if ! started_with_sudo && ! has_journal_group; then
        printf "\t${RED}Running without sudo and outside systemd-journal group (limited view).${RES}\n" >&2
        printf "\t${CYAN}Run with 'sudo %s' if you want full log access.${RES}\n" "$0" >&2
    fi

    local boot_choice
    read -r -p $'\n\tView (c)urrent boot or (p)revious boot? [c/p]: ' boot_choice
    case "${boot_choice,,}" in
        p|prev|previous)
            journalctl -b -1 || true
            ;;
        c|curr|current|"")
            journalctl -qf -b || true
            ;;
        *)
            printf "\t${RED}Invalid boot option. Returning to submenu.${RES}\n"
            ;;
    esac
}

vifo() {
    printf "\n\t${CYAN}1). Follow Logs (current or previous boot).${RES}\n"
    printf "\t${BLUE}2). View Live Logs.${RES}\n"

    local i sub_choice
    for ((i = 1; i <= 2; i++)); do
        read -r -p $'\n\tEnter your choice (1-2): ' sub_choice
        if [[ ! "$sub_choice" =~ ^[1-2]$ ]]; then
            if ((i == 1)); then
                printf "\n\t${RED}Invalid choice. 1 attempt remaining.${RES}\n"
            else
                printf "\n\t${RED}Invalid choice. Returning to main menu.${RES}\n"
            fi
            continue
        fi

        case "$sub_choice" in
            1)
                printf "\n\t${PURPLE}You selected Follow Logs.${RES}\n"
                follow_boot_logs
                ;;
            2)
                printf "\n\t${PURPLE}You selected View Live Logs.\n${RES}\n"
                run_live_logs
                ;;
        esac
        return 0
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
