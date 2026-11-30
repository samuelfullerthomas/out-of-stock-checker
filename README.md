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
