# Spare Forge Data Room

## Purpose
A lightweight, GitHub-first workspace for managing Ex-Japan spare-parts catalogue data and vehicle compatibility information for the Kenya market.

## Folder map

| File | Use |
|---|---|
| `vehicle-master.csv` | One row per vehicle configuration |
| `engine-master.csv` | Toyota and other engine-code specifications with source links |
| `parts-master.csv` | One row per sellable part or catalogue item |
| `fitment-template.csv` | One row per verified vehicle/part fitment |
| `CHANGELOG.md` | Human-readable data and process changes |

## Record standards

- IDs: use stable IDs such as `VEH-000001`, `ENG-TY-0001`, `PART-000001`, and `FIT-000001`.
- Units: engine displacement in both cc and litres where known; years as four-digit years.
- Side/position: use controlled values such as `LEFT`, `RIGHT`, `FRONT`, `REAR`, `FRONT_LEFT`, `FRONT_RIGHT`, `REAR_LEFT`, `REAR_RIGHT`, `N/A`.
- Condition: use `USED`, `NEW`, `REFURBISHED`, `AFTERMARKET`, or `VERIFY`.
- Availability: use `IN_STOCK`, `ON_ORDER`, `SOURCING`, `OUT_OF_STOCK`, or `VERIFY`.
- Unknown values: leave blank or use `VERIFY`; never infer compatibility from a similar model name.
- Currency: prices are numeric KES values in the catalogue source; do not include currency symbols in CSV cells.

## Research and verification policy

Engine specifications may be recorded as verified independently of vehicle fitment. A verified displacement does **not** prove that an engine fits a particular year, chassis or market variant. Model/chassis/year/engine combinations must be supported by a model-specific source before entering the vehicle master or fitment table.

## Recommended workflow (mobile-friendly)

1. Open this repository in GitHub on your phone.
2. Open the required CSV and use the pencil icon to edit, or upload a prepared CSV.
3. Commit with a clear message, e.g. `Add verified Toyota 2TR vehicle records`.
4. Review the diff before committing. Do not overwrite unrelated rows.
5. Update `CHANGELOG.md` with the source and verification notes.
6. Only publish/import records after fitment, price, stock and image checks.

## Shopify mapping

Map `part_id` to an internal SKU; `title` to product title; `description` to product description; `price_kes` to price; `quantity_in_stock` to inventory quantity; `image_url` to product image; and vehicle/technical fields to metafields. Shopify import headers must be checked against the current Shopify CSV format before import.

## Data quality checklist

- [ ] Make, model, model code/chassis and production years confirmed
- [ ] Engine code, displacement and fuel confirmed where applicable
- [ ] OEM/reference number checked against a reliable source or physical label
- [ ] Position/side confirmed for directional parts
- [ ] Fitment relationship verified (not assumed)
- [ ] Condition, quantity, location, price and warranty confirmed
- [ ] Source and verification date recorded
- [ ] Images are of the actual or accurately representative item and legally usable

## Security

This repository is public. Store only non-sensitive catalogue/reference data. Never store passwords, access tokens, private customer information, payment data, or supplier confidential documents here. Use GitHub Secrets or an appropriate private system for credentials.
