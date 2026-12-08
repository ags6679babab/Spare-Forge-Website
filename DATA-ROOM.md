# Spare Forge Fast Data Room

Central index for the Spare Forge product, vehicle-fitment and website working data. This room lives in GitHub so it can be edited from Android or a laptop without local storage-heavy software.

## Start here

- [Data room guide](data-room/README.md)
- [Vehicle master](data-room/vehicle-master.csv)
- [Engine master](data-room/engine-master.csv)
- [Parts master](data-room/parts-master.csv)
- [Fitment template](data-room/fitment-template.csv)
- [Changelog](data-room/CHANGELOG.md)

## Current build status

- Data-room structure: created
- Initial Toyota engine specifications: 7 records entered with source links
- Toyota vehicle/chassis/year combinations: not yet populated; requires model-specific source verification
- Toyota gearbox codes: next research module
- Parts and fitment records: templates only; do not assume compatibility

## Working rules

1. Never guess an OEM number, engine code, fitment, condition, warranty or stock quantity. Mark unknown values `VERIFY` or leave them blank.
2. Keep one record per vehicle, engine or fitment relationship; use stable internal IDs.
3. Record source and verification date for technical claims.
4. Do not commit passwords, API keys, customer personal data, payment details or private credentials.
5. Validate CSV headers before importing into Shopify or another system.

## Repository

This data room is part of [Spare-Forge-Website](https://github.com/ags6679babab/Spare-Forge-Website). Existing website/theme files are left untouched.
