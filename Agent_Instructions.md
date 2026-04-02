# Agentforce – Sunscreen Finder (setup)

## Datos (Product2)
- **Objeto**: `Product2` (estándar)
- **Campos**:
  - `Brand__c` (Text 100)
  - `SPF__c` (Number 3,0)
  - `Capacity_ml__c` (Number 4,0)
  - `Price__c` (Currency 8,2)
  - `Filter_Type__c` (Picklist: Mineral, Chemical, Hybrid)

## Acciones invocables (Apex)
Salesforce limita a **1 `@InvocableMethod` por clase**, por eso se publican en 3 clases:
- `SunscreenAgentActions.SearchSunscreens`
  - **Inputs**: `spf`, `filterType`, `maxPrice`
  - **Output**: `List<Product2>`
- `SunscreenSkinAdviceAction.GetSkinAdvice`
  - **Input**: `skinType`
  - **Output**: `List<Product2>`
- `SunscreenBrandComparisonAction.GetBrandComparison`
  - **Inputs**: `brandA`, `brandB`
  - **Output**: `List<Product2>`

## Catálogo (UI)
- **LWC**: `sunscreenCatalog`
- **Apex**: `SunscreenController.getCatalog(filters)`

## Carga de datos (manual)
En este repo se incluye `seedData.csv` con 50 productos de ejemplo.

Sugerencia:
- Importar en **Data Import Wizard** (Products) o **Data Loader** a `Product2`.
- Mapear columnas:
  - `Name` → Name
  - `Family` → Family
  - `IsActive` → IsActive
  - `Brand__c` → Brand__c
  - `SPF__c` → SPF__c
  - `Capacity_ml__c` → Capacity_ml__c
  - `Price__c` → Price__c
  - `Filter_Type__c` → Filter_Type__c

