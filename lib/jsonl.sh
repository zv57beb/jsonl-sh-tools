# shellcheck shell=bash
# Shared helpers for JSONL shell tools.

jsonl_source() {
  local file="${1:--}"
  if [ "$file" = "-" ]; then
    cat
  else
    cat -- "$file"
  fi
}

jsonl_has_content() {
  local value="${1//[[:space:]]/}"
  [ -n "$value" ]
}

jsonl_count_total() {
  local file="${1:--}"
  local line count=0
  while IFS= read -r line || [ -n "$line" ]; do
    count=$((count + 1))
  done < <(jsonl_source "$file")
  printf '%s\n' "$count"
}

jsonl_count_nonempty() {
  local file="${1:--}"
  local line count=0
  while IFS= read -r line || [ -n "$line" ]; do
    if jsonl_has_content "$line"; then
      count=$((count + 1))
    fi
  done < <(jsonl_source "$file")
  printf '%s\n' "$count"
}

jsonl_count_key() {
  local file="${1:--}"
  local key="$2"
  local pattern
  local line count=0
  pattern=$(printf '"%s":' "$key")
  while IFS= read -r line || [ -n "$line" ]; do
    if [[ "$line" == *"$pattern"* ]]; then
      count=$((count + 1))
    fi
  done < <(jsonl_source "$file")
  printf '%s\n' "$count"
}

jsonl_head() {
  local file="${1:--}"
  local limit="$2"
  local skip="$3"
  local line seen=0 printed=0
  while IFS= read -r line || [ -n "$line" ]; do
    jsonl_has_content "$line" || continue
    if [ "$seen" -lt "$skip" ]; then
      seen=$((seen + 1))
      continue
    fi
    if [ "$printed" -ge "$limit" ]; then
      break
    fi
    printf '%s\n' "$line"
    printed=$((printed + 1))
    seen=$((seen + 1))
  done < <(jsonl_source "$file")
}
