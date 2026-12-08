# Spare Forge Fast Data Room

Central index for the Spare Forge product, vehicle-fitment and website working data. This room lives in GitHub so it can be edited from Android or a laptop without local storage-heavy software.

## Start here

- [`data-room/README.md`](data-room/README.md) — operating guide and folder map
- [`data-room/vehicle-master.csv`](data-room/vehicle-master.csv) — vehicle reference records
- [`data-room/parts-master.csv`](data-room/parts-master.csv) — spare-parts catalogue records
- [`data-room/fitment-template.csv`](data-room/fitment-template.csv) — vehicle-to-part compatibility records
- [`data-room/CHANGELOG.md`](data-room/CHANGELOG.md) — changes and verification log

## Working rules

1. Never guess an OEM number, engine code, fitment, condition, warranty or stock quantity. Mark unknown values `VERIFY` or leave them blank.
2. Keep one record per vehicle, part or fitment relationship; use stable internal IDs.
3. Record source and verification date for technical claims.
4. Do not commit passwords, API keys, customer personal data, payment details or private credentials.
5. Validate CSV headers before importing into Shopify or another system.

## Repository

This data room is part of [`Spare-Forge-Website`](https://github.com/ags6679babab/Spare-Forge-Website). Existing website/theme files are left untouched.
