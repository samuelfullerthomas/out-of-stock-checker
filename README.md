# out-of-stock-checker

Sends a phone notification when a sold-out product on a Shopify store comes back in stock.

A GitHub Actions workflow runs every 30 minutes and reads each product's stock from its
Shopify `.js` endpoint. When a product comes back in stock it sends a push through
[ntfy](https://ntfy.sh) and opens an `In stock: <name>` issue as a record. When the product
sells out again it closes the issue, so the next restock pushes again.

## Phone notifications

1. Install the ntfy app (iOS or Android).
2. Subscribe to the topic stored in the `NTFY_TOPIC` repo secret. Anyone who knows the
   topic can read and send to it, so keep it hard to guess.

To change the topic: `gh secret set NTFY_TOPIC`.

## Schedule

GitHub drops most scheduled runs on quiet repos (about one a day got through), so
[cron-job.org](https://cron-job.org) starts the workflow every 30 minutes instead. The
`schedule:` in the workflow stays as a backup; overlapping runs are harmless.

The cron-job.org job sends:

- `POST https://api.github.com/repos/samuelfullerthomas/out-of-stock-checker/actions/workflows/check-stock.yml/dispatches`
- Headers: `Accept: application/vnd.github+json`, `Authorization: Bearer <token>`,
  `X-GitHub-Api-Version: 2022-11-28`, `Content-Type: application/json`
- Body: `{"ref":"main"}`

GitHub answers `204 No Content`. The token is a fine-grained personal access token for this
repo only, with **Actions: Read and write**. When it expires, the job starts failing and
cron-job.org emails you.

## Add a product

Add an entry to `products.json` with the product page URL from any Shopify store
(the URL has `/products/` in it):

```json
{ "name": "Something", "url": "https://shop.example.com/products/something" }
```

## Test it

Run the workflow by hand from the Actions tab. Its `products` input takes a JSON array to
check instead of `products.json`, so you can point it at something that is in stock.

Locally, `DRY_RUN=1 ./check-stock.sh` prints each product's stock without pushing or
touching issues. It needs `curl` and `jq`.

## Failures

A URL that isn't a Shopify product fails the run, and GitHub emails you about it. A store
that rate-limits or blocks the request only logs a warning, so glance at the Actions tab
now and then.
