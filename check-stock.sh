#!/usr/bin/env bash
# Checks each Shopify product listed in products.json. While a product is in stock it
# keeps one open issue for it (GitHub emails you when the issue opens), and closes that
# issue when the product sells out again, so the next restock opens a fresh one.
#
# Usage: ./check-stock.sh [products-file]
# DRY_RUN=1 prints each product's stock status without touching issues.
set -euo pipefail

products_file="${1:-products.json}"
label="in-stock"
failed=0

if [[ -z "${DRY_RUN:-}" ]]; then
  gh label create "$label" --color 2da44e --description "Product is in stock" --force >/dev/null
  open_issues=$(gh issue list --label "$label" --state open --limit 200 --json number,title)
fi

while IFS=$'\t' read -r name url; do
  url="${url%/}"
  # curl retries a 429 after the store's Retry-After. A fetch that still fails is only a
  # warning, so a passing rate limit doesn't send a failed-run email every half hour.
  if ! available=$(curl -fsS --retry 2 --max-time 20 "$url.js" | jq -r '.available'); then
    echo "::warning::Could not fetch stock for $name ($url)"
    continue
  fi
  if [[ "$available" != "true" && "$available" != "false" ]]; then
    echo "::warning::$name: no stock field in the response, is $url a Shopify product page?"
    failed=1
    continue
  fi

  echo "$name: $([[ "$available" == "true" ]] && echo "in stock" || echo "sold out")"
  [[ -n "${DRY_RUN:-}" ]] && continue

  title="In stock: $name"
  issue=$(jq -r --arg t "$title" 'first(.[] | select(.title == $t) | .number) // empty' <<<"$open_issues")

  if [[ "$available" == "true" && -z "$issue" ]]; then
    gh issue create \
      --title "$title" \
      --label "$label" \
      --assignee "${GITHUB_REPOSITORY_OWNER:-@me}" \
      --body "$name is in stock: $url"
  elif [[ "$available" == "false" && -n "$issue" ]]; then
    gh issue close "$issue" --comment "Sold out again."
  fi
done < <(jq -r '.[] | [.name, .url] | @tsv' "$products_file")

exit "$failed"
