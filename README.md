# Laurence — watch shop POS and inventory

Rails 8 + PostgreSQL + Hotwire + Tailwind.

## What works so far
- Home page with quick buttons (Sell, Buy, Add customer, Find watch, Invoices, Customers) and today's numbers
- **Buy a watch**: pick or quickly add the seller, enter the watch, take/upload photos, add several watches from one seller
- **Sell a watch**: pick the watch first; who you bought it from shows automatically; pick or add the buyer by name/phone on the same screen; partial payments
- Invoices with sequential numbers (INV-0001), payments, cancel (watch goes back to stock), print
- Watches are unique pieces with a stock code (W-00001) and status (In stock / Reserved / Sold)
- Customers can't be deleted while they have watches or invoices
- Owner and staff users

## Run locally
```
bin/setup
OWNER_PASSWORD=choose-one bin/rails db:seed   # creates owner@laurence.local
bin/dev
```

## Tests
```
bin/rails test
```
