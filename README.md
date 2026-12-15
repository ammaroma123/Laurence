# Laurence — watch shop POS and inventory

Rails 8 + PostgreSQL + Hotwire + Tailwind.

## What works so far
- Jewelry, watches and branded jewelry with the shop code series (LJ-J, LJ-CJ, LJ-CBJ, LJ-J-SR, LJ-W-SR, LJ-BJ-SR, LJ-J-DAV), never skipped or reused
- Shop locations from the map (1A-8F, M1/M2, O1/O2, tray suffix like 3B-2)
- Movement log (S, R, RS, M), daily count sheet, supplier stock cards (cost owner-only), printable tray cards
- Settings: shop name and accent colour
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
