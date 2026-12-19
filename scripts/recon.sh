#!/usr/bin/env bash
#
# recon.sh — Reconhecimento do alvo antes dos ataques de força bruta
# Laboratório Medusa + Kali Linux (ambiente isolado / host-only)
#
# Uso:   ./recon.sh <IP_DO_ALVO>
# Ex.:   ./recon.sh 192.168.56.102
#
# ⚠️  Use SOMENTE contra máquinas que você controla e está autorizado a testar.

set -euo pipefail

ALVO="${1:-}"
OUT_DIR="$(dirname "$0")/../images"

if [[ -z "$ALVO" ]]; then
  echo "Uso: $0 <IP_DO_ALVO>"
  echo "Ex.: $0 192.168.56.102"
  exit 1
fi

mkdir -p "$OUT_DIR"

echo "[*] Alvo: $ALVO"
echo "[*] Saídas serão salvas em: $OUT_DIR"
echo

echo "[1/3] Testando conectividade (ping)..."
ping -c 3 "$ALVO" || { echo "[!] Alvo inacessível. Verifique a rede host-only."; exit 1; }
echo

echo "[2/3] Varredura de portas e versões (Nmap)..."
nmap -sV -p 21,22,23,80,139,445,3306 "$ALVO" -oN "$OUT_DIR/nmap_servicos.txt"
echo "    -> $OUT_DIR/nmap_servicos.txt"
echo

echo "[3/3] Enumeração de usuários SMB (Nmap NSE)..."
nmap --script smb-enum-users,smb-enum-shares -p 445 "$ALVO" -oN "$OUT_DIR/smb_enum.txt" || true
echo "    -> $OUT_DIR/smb_enum.txt"
echo

echo "[+] Reconhecimento concluído. Serviços-alvo deste lab: FTP(21), HTTP/DVWA(80), SMB(445)."
