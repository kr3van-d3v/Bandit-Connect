#!/usr/bin/env bash

set -u

#========== COLORES ==========
greenColour="\e[0;32m\033[1m"
redColour="\e[0;31m\033[1m"
blueColour="\e[0;34m\033[1m"
yellowColour="\e[0;33m\033[1m"
purpleColour="\e[0;35m\033[1m"
turquoiseColour="\e[0;36m\033[1m"
grayColour="\e[0;37m\033[1m"
endColour="\033[0m\e[0m"

#========== CONFIG ==========
HOST="bandit.labs.overthewire.org"
PORT="2220"
SCRIPT_NAME="$(basename "$0")"

#========== LIMPIEZA ==========
cleanup() {
    stty echo 2>/dev/null || true
    tput cnorm 2>/dev/null || true
}

on_interrupt() {
    cleanup
    echo -e "\n${redColour}[!] Saliendo...${endColour}"
    exit 1
}

trap cleanup EXIT
trap on_interrupt INT TERM

#========== FUNCIONES ==========
banner() {
    clear
    echo -e "${turquoiseColour}"
    echo " ██████╗  █████╗ ███╗   ██╗██████╗ ██╗████████╗"
    echo " ██╔══██╗██╔══██╗████╗  ██║██╔══██╗██║╚══██╔══╝"
    echo " ██████╦╝███████║██╔██╗ ██║██║  ██║██║   ██║   "
    echo " ██╔══██╗██╔══██║██║╚██╗██║██║  ██║██║   ██║   "
    echo " ██████╦╝██║  ██║██║ ╚████║██████╔╝██║   ██║   "
    echo " ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═══╝╚═════╝ ╚═╝   ╚═╝   "
    echo -e "${endColour}"
    echo -e "${grayColour}              Connect Bandit by KREVAN${endColour}"
    echo
}

show_help() {

    printf "\n${turquoiseColour}Uso:${endColour}\n"
    printf "  ./%s\n" "$SCRIPT_NAME"
    printf "  ./%s <nivel>\n" "$SCRIPT_NAME"
    printf "  ./%s <nivel> <contraseña>\n" "$SCRIPT_NAME"
    printf "  ./%s -h | --help\n" "$SCRIPT_NAME"

    printf "\n${turquoiseColour}Descripción:${endColour}\n"
    printf "  Script para conectarte rápidamente a OverTheWire Bandit usando sshpass.\n"

    printf "\n${turquoiseColour}Ejemplos:${endColour}\n"
    printf "  ./%s\n" "$SCRIPT_NAME"
    printf "  ./%s 3\n" "$SCRIPT_NAME"
    printf "  ./%s 3 \"bandit_password\"\n" "$SCRIPT_NAME"

    printf "\n${turquoiseColour}Notas:${endColour}\n"
    printf "  - Si no pasas argumentos, el script te los pedirá.\n"
    printf "  - La contraseña se oculta si se introduce en modo interactivo.\n"
    printf "  - Requiere: ssh, sshpass\n"
}

error_exit() {
    echo -e "${redColour}[!] $1${endColour}"
    exit 1
}

check_dependencies() {
    local missing=()

    command -v ssh >/dev/null 2>&1 || missing+=("ssh")
    command -v sshpass >/dev/null 2>&1 || missing+=("sshpass")
    command -v tput >/dev/null 2>&1 || missing+=("tput")

    if (( ${#missing[@]} > 0 )); then
        error_exit "Faltan dependencias: ${missing[*]}"
    fi
}

loading_animation() {
    local level="$1"
    local frames=("." ".." "...")
    tput civis 2>/dev/null || true

    for _ in {1..3}; do
        for frame in "${frames[@]}"; do
            printf "\r${yellowColour}[+] Conectando a bandit%s%s   ${endColour}" "$level" "$frame"
            sleep 0.30
        done
    done

    printf "\r${greenColour}[+] Conectando a bandit%s... listo.${endColour}\n" "$level"
    tput cnorm 2>/dev/null || true
    sleep 0.35
}

validate_level() {
    local level="$1"

    [[ -z "$level" ]] && error_exit "No ingresaste ningún nivel."
    [[ ! "$level" =~ ^[0-9]+$ ]] && error_exit "El nivel debe ser un número."
}

prompt_level() {
    printf "${blueColour}[?]${endColour} ${grayColour}Ingresa el nivel de Bandit:${endColour} "
    read -r bandit_level
}

prompt_password() {
    printf "${purpleColour}[?]${endColour} ${grayColour}Ingresa la contraseña:${endColour} "
    stty -echo
    read -r bandit_pass
    stty echo
    echo
}

connect_bandit() {
    local level="$1"
    local password="$2"
    local user="bandit${level}"

    echo -e "${turquoiseColour}[i]${endColour} ${grayColour}Usuario:${endColour} ${greenColour}${user}${endColour}"
    echo -e "${turquoiseColour}[i]${endColour} ${grayColour}Host:${endColour} ${greenColour}${HOST}${endColour}"
    echo -e "${turquoiseColour}[i]${endColour} ${grayColour}Puerto:${endColour} ${greenColour}${PORT}${endColour}"
    echo

    sshpass -p "$password" ssh \
        -o StrictHostKeyChecking=no \
        -o UserKnownHostsFile=/dev/null \
        -p "$PORT" \
        "${user}@${HOST}"
}

#========== MAIN ==========
main() {
    local bandit_level="${1:-}"
    local bandit_pass="${2:-}"

    case "${bandit_level:-}" in
        -h|--help)
            banner
            show_help
            exit 0
            ;;
    esac

    check_dependencies
    banner

    if [[ -z "$bandit_level" ]]; then
        prompt_level
    fi

    validate_level "$bandit_level"

    if [[ -z "$bandit_pass" ]]; then
        prompt_password
    fi

    [[ -z "$bandit_pass" ]] && error_exit "No ingresaste ninguna contraseña."

    loading_animation "$bandit_level"
    connect_bandit "$bandit_level" "$bandit_pass"
}

main "$@"
