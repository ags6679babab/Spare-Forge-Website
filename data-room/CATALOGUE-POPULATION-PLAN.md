# Spare Forge catalogue: architecture and population plan

## Scope
A scalable catalogue for cars, motorcycles, trucks, buses, tractors, vans, hybrids and EVs. Keep generic reference data separate from Spare Forge stock and prices.

## Data model
- catalog_vehicles: make, model, generation, model/chassis code, production range and market.
- catalog_engines: engine codes and technical specifications.
- catalog_vehicle_engines: vehicle/engine/year/transmission relationships.
- catalog_categories: hierarchical category tree.
- catalog_parts: part identity, brand, OEM and aftermarket references, specifications and images.
- catalog_part_fitments: explicit part-to-vehicle/engine compatibility, year range, side/position and evidence.
- catalog_inventory: Spare Forge location, condition, quantity, KES price, availability and warranty.
- catalog_sources and catalog_import_batches: provenance, import history, validation and approval.

## Data sourcing
1. Import supplier spreadsheets and catalogues where Spare Forge has permission to use the data.
2. Use public government datasets for basic vehicle/manufacturer identity where relevant. NHTSA vPIC is useful for manufacturer-reported US-market vehicle/VIN data; it is not a global spare-parts fitment catalogue.
3. Use manufacturer manuals and parts diagrams to verify engine specifications, OEM references and fitment.
4. Evaluate a licensed commercial catalogue provider such as TecAlliance/TecDoc or JATO where suitable. Check contractual rights for storage, display, caching, territory and redistribution before importing.
5. Prioritise Kenya-relevant Japanese imports and locally common commercial vehicles, then expand based on supplier demand.

## Import pipeline
1. Register every source and its licence/permission.
2. Stage raw CSV/XLSX/API rows; never publish directly.
3. Normalize make/model/category/units and deduplicate OEM/part numbers.
4. Validate required columns, year ranges, duplicate keys, image URLs and source attribution.
5. Match vehicle/engine records; ambiguous fitment goes to manual review.
6. Approve verified records and publish only approved rows.
7. Keep inventory, price and quantity separate from generic reference data; these must come from Spare Forge stock or a supplier feed.
8. Record source, batch, reviewer and verification date.

## Publication policy
Unverified data remains private/draft. Do not infer fitment from a similar model name. Do not invent price, quantity, warranty, OEM numbers or availability. Where stock is unknown, show “Request availability”.

## Rollout
Phase 1: schema, categories, import templates, validation and admin review.
Phase 2: Kenya-first vehicle and engine master, starting with Toyota, Nissan, Mitsubishi, Mazda, Subaru, Honda, Suzuki, Isuzu, Hino and common European makes.
Phase 3: supplier part and fitment imports, prioritising engines, gearboxes, lighting, braking, suspension and body parts.
Phase 4: motorcycles, trucks, buses, tractors, hybrid and EV catalogues.
Phase 5: licensed catalogue integration and scheduled supplier feed sync.

## Existing templates
data-room/vehicle-master.csv, data-room/engine-master.csv, data-room/parts-master.csv and data-room/fitment-template.csv are the initial import formats. Rows marked VERIFY are templates/examples, not confirmed inventory or fitment.

## Deployment
The SQL migration is stored in GitHub. It still needs review and execution in the connected Supabase project's SQL Editor. A GitHub commit does not execute SQL or populate Supabase.
