# out-of-stock-checker

Emails me when a sold-out product on a Shopify store comes back in stock.

A GitHub Actions workflow runs every 30 minutes and reads each product's stock from its
Shopify `.js` endpoint. When a product is in stock it opens an `In stock: <name>` issue
assigned to the repo owner, which GitHub emails out. When the product sells out again it
closes the issue, so the next restock opens a new one.

## Add a product

Add an entry to `products.json` with the product page URL from any Shopify store
(the URL has `/products/` in it):

```json
{ "name": "Something", "url": "https://shop.example.com/products/something" }
```

## Run it locally

```bash
DRY_RUN=1 ./check-stock.sh
```

Needs `curl`, `jq` and, without `DRY_RUN`, an authenticated `gh`.

## Email

Issue emails need GitHub notification emails on for repos you watch
(Settings → Notifications). A URL that isn't a Shopify product fails the run, and GitHub
emails that too. A store that rate-limits or blocks the request only logs a warning, so
glance at the Actions tab now and then.
