# UX403 Exercise 17: Create the Filter Area of an Analytical List Page

## Objective

The **filter area** of an Analytical List Page (ALP) gets a **visual filter**: a bar chart *Sales by Product Category*. Selecting bars filters the chart and the table in the content area. The visual filter also has a value help.

In the course, this exercise extends the Ex16 view `ZCDS_UX403_ALP_##` and the Ex16 app. Here it is built as an **independent copy**: the Ex16 final state under new names, plus the Ex17 changes. Ex16 stays unchanged.

**State of this repository: starter setup (15.12.2026).** The repository structure, conventions and backend source are prepared. The backend objects and the Fiori Elements app do not exist yet. See [Status](#status).

---

## Relation to the other UX403 repositories

- Exercises 05 to 13: `fiorielements-sadl`. Exercise 14: `ux403-ex14-object-page-chart`. Exercise 15: `ux403-ex15-overview-page`.
- Exercise 16: `ux403-ex16-ContentArea` (ALP content area: chart and analytical table). **This repository starts from its final state.**
- Exercise 18: `ux403-ex18-TitleArea` starts from the final state of this repository.
- From Exercise 14 on, **each exercise has its own repository**, with its own ABAP package and its own app.

This repository is **independent**: no shared Git history, no submodule, no shared ABAP package. Useful conventions were **copied** (see [Conventions carried over](#conventions-carried-over)).

---

## System landscape

```text
 Office network                                      Other computers
 ┌──────────────────────────────────────┐   ┌──────────────────────────────┐
 │ ADT: CDS view, metadata extension    │   │ VS Code + Claude Code        │
 │ /IWFND/MAINT_SERVICE                 │   │ fiorielements-FE/            │
 │ VS Code: Fiori generator, live       │   │ mock data only               │
 │ preview, deploy ── company sandbox   │   │                              │
 │ abapGit (in the sandbox) ─┐          │   │                              │
 └───────────────────────────┼──────────┘   └──────────────┬───────────────┘
                             ▼                             │ git push/pull
                ┌──────────────────── GitHub ──────────────▼──┐
                │  src/ (abapGit)          fiorielements-FE/  │
                └─────────────────────────────────────────────┘
```

- **The company sandbox is the source of truth for `src/`.** Objects are created in ADT and serialized by abapGit. Never edit `src/` by hand.
- **Git is the source of truth for everything else** (`README.md`, `.abapgit.xml`, `fiorielements-FE/`).
- A computer **in the office network** reaches the sandbox directly: the app is generated, previewed live and deployed there. Other computers run the app with **mock data** only.
- IDES is not used for this exercise.

---

## Names

`##` from the course is replaced by `00`, as in the previous exercises. The suffix `ALPF` (ALP + filter area) keeps the objects apart from Ex16 (`ALP`).

| Item | Name | Note |
|---|---|---|
| ABAP package | `ZCODE_GIT_UX403_EX17_ALPF` | linked to this repository with abapGit |
| CDS view (query) | `ZCDS_UX403_ALPF_00` | SQL view `ZCDSUX403ALPF00`, `@Analytics.query: true`, `@OData.publish: true` |
| Metadata extension | `ZCDS_UX403_ALPF_00_UI` | all `@UI.*` annotations |
| OData service | `ZCDS_UX403_ALPF_00_CDS` | generated on activation |
| Main entity | `ZCDS_UX403_ALPF_00` | entity type `ZCDS_UX403_ALPF_00Type` (generated) |
| Fiori Elements app | folder `fiorielements-FE/`, app ID `ztrainalpf.salesfilter` (**proposal**) | confirm before generation, fixed afterwards |
| Deployment | BSP `ZUX403_ALPF`, package `$ZCODE_UX403_UI` | local package, never the abapGit package |

---

## Before Scaffolding

### In the company sandbox (office network)

- [ ] **Ex16 works.** `ZCDS_UX403_ALP_00` is active and its service returns data (the cube `SEPM_P_SalesOrderItemCube` is then known to work).
- [ ] **Names are free.** No `ZCDS_UX403_ALPF_00`, SQL view `ZCDSUX403ALPF00` or package `ZCODE_GIT_UX403_EX17_ALPF` exists yet.
- [ ] **Gateway system alias** for the service registration (same as for Ex16).
- [ ] **SAPUI5 version** of the sandbox (1.136 for Ex15; check whether it is unchanged).
- [ ] **Local package `$ZCODE_UX403_UI`** exists.

### On the working computer

- [ ] Repository cloned, local Claude Code files in place, claude-git-guard installed.
- [ ] Node.js 22.13 or newer; Fiori MCP and UI5 MCP servers registered for this folder (local scope is per folder).

---

## Pieces Needed

| Layer | Piece | Where |
|---|---|---|
| Backend | Query CDS view on the cube (Ex16 state, new names) | sandbox → `src/` |
| Backend | Metadata extension: Ex16 annotations + presentation variant `VisualFilter`, bar chart `ChartVFSalesByCategory`, selection field `ProductCategory` | sandbox → `src/` |
| Backend | OData service `ZCDS_UX403_ALPF_00_CDS`, registered as **local object** | sandbox only (not in Git) |
| Front end | Fiori Elements V2 ALP (as in Ex16) | `fiorielements-FE/` |
| Front end | Local annotations: `Common.ValueList#VisualFilter` (visual filter) and `Common.ValueList` (value help) on `ProductCategory` | `fiorielements-FE/webapp/annotations/annotation.xml` |

---

## Training Deviation

| Official exercise | This repository |
|---|---|
| Extends `ZCDS_UX403_ALP_##` and the project `alp.student##` from Ex16 | Independent copy: new view, service, package and app with the Ex16 final state, then the Ex17 changes |
| Course system, SAP Cloud Platform (now SAP BTP) trial and SAP Business Application Studio | Company sandbox; SAP Fiori tools in VS Code, connected directly (no destination) |
| UI annotations directly in the CDS view | `@UI.*` in a metadata extension. `@Analytics*`, `@EndUserText` and `@OData.publish` stay in the view. |
| Value lists added in `annotation.xml` with Guided Development | Same. Exception to the rule *backend UI annotations in CDS*: the visual filter needs `Common.ValueList` with `PresentationVariantQualifier`, which the course adds as a local annotation. |
| Module name `alp.student##` | App ID `ztrainalpf.salesfilter` (proposal) |

---

# Implementation Steps

## 1. Prepare the sandbox

1. Complete the checklist [Before Scaffolding](#before-scaffolding).
2. Create the package `ZCODE_GIT_UX403_EX17_ALPF`, of the same type as `ZCODE_GIT_UX403_EX16_ALP`. Use a neutral description.
3. In abapGit: **New Online** → URL of this repository, branch `main`, package `ZCODE_GIT_UX403_EX17_ALPF`.

## 2. CDS view `ZCDS_UX403_ALPF_00`

Same as the Ex16 view; only names and label differ. Take over any fix made in Ex16 (for example currency semantics) before activating.

```abap
@AbapCatalog.sqlViewName: 'ZCDSUX403ALPF00'
@AbapCatalog.compiler.compareFilter: true
@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'UX403 ALP Filter Area'
@Analytics.query: true
@Metadata.allowExtensions: true
@OData.publish: true

define view ZCDS_UX403_ALPF_00
  as select from SEPM_P_SalesOrderItemCube( P_DisplayCurrency: 'USD' )
{
      @EndUserText.label: 'Sales Order'
  key SalesOrder,
      @EndUserText.label: 'Sales Order Item'
  key SalesOrderItem,
      @EndUserText.label: 'Product'
      Product,
      @EndUserText.label: 'Product Category'
      ProductCategory,
      @EndUserText.label: 'Product Type'
      ProductType,
      @EndUserText.label: 'Customer'
      @AnalyticsDetails.query.display: #TEXT_KEY
      Customer,
      @EndUserText.label: 'Gross Amount'
      GrossAmountInDisplayCurrency as GrossAmount,
      DisplayCurrency              as Currency
}
```

Activate (Ctrl+F3). Activation generates the service `ZCDS_UX403_ALPF_00_CDS`.

## 3. Metadata extension `ZCDS_UX403_ALPF_00_UI`

Ex16 annotations plus the Ex17 additions (marked `// Ex17`).

```abap
@Metadata.layer: #CORE
@UI.selectionPresentationVariant: [ { qualifier:                    'Default',
                                      presentationVariantQualifier: 'Default',
                                      selectionVariantQualifier:    'Default' } ]
@UI.presentationVariant: [ { qualifier:      'Default',
                             visualizations: [ { type: #AS_CHART, qualifier: 'ChartDefault' } ] },
                           // Ex17: visual filter
                           { qualifier:      'VisualFilter',
                             text:           'Filter: Sales by Product Category',
                             visualizations: [ { type: #AS_CHART, qualifier: 'ChartVFSalesByCategory' } ] } ]
@UI.chart: [ { qualifier:           'ChartDefault',
               title:               'Sales by Customer',
               chartType:           #COLUMN,
               dimensions:          [ 'Customer', 'ProductCategory' ],
               measures:            [ 'GrossAmount' ],
               dimensionAttributes: [ { dimension: 'Customer',        role: #CATEGORY },
                                      { dimension: 'ProductCategory', role: #CATEGORY } ],
               measureAttributes:   [ { measure: 'GrossAmount', role: #AXIS_1, asDataPoint: false } ] },
             // Ex17: bar chart of the visual filter
             { qualifier:           'ChartVFSalesByCategory',
               title:               'Sales by Product Category',
               chartType:           #BAR,
               dimensions:          [ 'ProductCategory' ],
               measures:            [ 'GrossAmount' ],
               dimensionAttributes: [ { dimension: 'ProductCategory', role: #CATEGORY } ],
               measureAttributes:   [ { measure: 'GrossAmount', role: #AXIS_1, asDataPoint: false } ] } ]
@UI.selectionVariant: [ { qualifier: 'Default', text: 'Default' } ]
annotate view ZCDS_UX403_ALPF_00 with
{
  @UI.lineItem: [ { position: 10 } ]
  SalesOrder;

  @UI.lineItem: [ { position: 20 } ]
  SalesOrderItem;

  @UI.lineItem: [ { position: 30 } ]
  Product;

  @UI.lineItem:       [ { position: 40 } ]
  @UI.selectionField: [ { position: 10 } ]   // Ex17: shows the visual filter in the filter area
  ProductCategory;

  @UI.lineItem: [ { position: 50 } ]
  Customer;

  @UI.lineItem: [ { position: 60 } ]
  GrossAmount;

  @UI.hidden: true
  Currency;
}
```

| Course | Annotation | Used by |
|---|---|---|
| Ex16 | line items, `Default` variants, `ChartDefault` | content area |
| Task 1.3 | `@UI.presentationVariant` `VisualFilter` → `ChartVFSalesByCategory` | visual filter (referenced from `Common.ValueList#VisualFilter`) |
| Task 1.4 | `@UI.chart` `ChartVFSalesByCategory`, bar chart | visual filter chart |
| Task 1.5 | `@UI.selectionField` on `ProductCategory` | makes the filter visible in the filter area |

Activate.

## 4. Register the OData service as a local object

1. `/IWFND/MAINT_SERVICE` → **Add Service** → system alias from the checklist → search `ZCDS_UX403_ALPF_00_CDS`.
2. In the package assignment, choose **Local Object** (`$TMP`).

## 5. Verify the service

- `$metadata` of `/sap/opu/odata/sap/ZCDS_UX403_ALPF_00_CDS/` contains the entity set `ZCDS_UX403_ALPF_00` with aggregation metadata (as in Ex16).
- `ZCDS_UX403_ALPF_00_CDS_VAN` additionally contains `UI.PresentationVariant#VisualFilter`, `UI.Chart#ChartVFSalesByCategory` and `UI.SelectionFields` with `ProductCategory`.
- If the old state is returned, clear the caches (`/IWFND/CACHE_CLEANUP`, `/IWBEP/CACHE_CLEANUP`).

## 6. Push the backend with abapGit

Commit e.g. `Ex17: ALP filter area view and metadata extension`, push to `main`. Expected: package, one DDLS, one DDLX, `IWSV`, `IWMO`, `IWVB`, maybe one `SUSH` (check its content). **Not expected:** `SICF`, `IWSG`.

## 7. Generate the Fiori Elements app (office network)

Same generator values as Ex16, with the new names:

| Generator step | Value |
|---|---|
| Template | Analytical List Page (OData V2) |
| Service / main entity | `ZCDS_UX403_ALPF_00_CDS` / `ZCDS_UX403_ALPF_00` |
| Qualifier | `Default` |
| Table type / multi select / auto hide / smart variant management | Analytical / No / Yes / No |
| Module / namespace | `salesfilter` / `ztrainalpf` (confirm first) |
| Title / description | `UX403 ALP Filter Area` / `UX403 ALP Filter Area.` |
| SAPUI5 version | as the sandbox |
| Deployment / FLP config | not added |

Clean-up as in Ex16: folder `fiorielements-FE/`, placeholders for host and client in `ui5*.yaml`, relative URLs in `.appGenInfo.json` and the app `README.md`, `.nvmrc` (`22`), `run_manifest_validation`, `run_ui5_linter`. Check the ALP settings in `manifest.json`.

**Test:** the content area works as in Ex16; the filter area shows *Product Category* only as a normal filter field.

## 8. Visual filter: `Common.ValueList#VisualFilter`

First check whether the Fiori MCP server offers it. Fallback: **SAP Fiori tools: Open Guided Development** → *Add a new visual filter*, **only step 3** (*Refer modeled Visual Filter to ALP annotations*); steps 1 and 2 are covered by the CDS annotations.

| Field | Value |
|---|---|
| Entity type | `ZCDS_UX403_ALPF_00Type` |
| Entity type property | `ProductCategory` |
| Collection path | `ZCDS_UX403_ALPF_00` |
| Presentation variant qualifier | `VisualFilter` |
| Local data property / value list property | `ProductCategory` / `ProductCategory` |

Then add `Qualifier="VisualFilter"` to the generated annotation. Expected result in `webapp/annotations/annotation.xml`:

```xml
<Annotations Target="SAP.ZCDS_UX403_ALPF_00Type/ProductCategory">
    <Annotation Term="Common.ValueList" Qualifier="VisualFilter">
        <Record Type="Common.ValueListType">
            <PropertyValue Property="CollectionPath" String="ZCDS_UX403_ALPF_00"/>
            <PropertyValue Property="PresentationVariantQualifier" String="VisualFilter"/>
            <PropertyValue Property="Parameters">
                <Collection>
                    <Record Type="Common.ValueListParameterInOut">
                        <PropertyValue Property="LocalDataProperty" PropertyPath="ProductCategory"/>
                        <PropertyValue Property="ValueListProperty" String="ProductCategory"/>
                    </Record>
                </Collection>
            </PropertyValue>
        </Record>
    </Annotation>
</Annotations>
```

The namespace prefix of the target (`SAP.`) depends on the generated alias; keep what the guide writes.

## 9. Value help of the visual filter: `Common.ValueList` without qualifier

In the same `<Annotations>` element:

```xml
<Annotation Term="Common.ValueList">
    <Record Type="Common.ValueListType">
        <PropertyValue Property="CollectionPath" String="ZCDS_UX403_ALPF_00"/>
        <PropertyValue Property="Parameters">
            <Collection>
                <Record Type="Common.ValueListParameterIn">
                    <PropertyValue Property="LocalDataProperty" PropertyPath="ProductCategory"/>
                    <PropertyValue Property="ValueListProperty" String="ProductCategory"/>
                </Record>
                <Record Type="Common.ValueListParameterOut">
                    <PropertyValue Property="LocalDataProperty" PropertyPath="ProductCategory"/>
                    <PropertyValue Property="ValueListProperty" String="ProductCategory"/>
                </Record>
                <Record Type="Common.ValueListParameterOut">
                    <PropertyValue Property="LocalDataProperty" PropertyPath="ProductType"/>
                    <PropertyValue Property="ValueListProperty" String="ProductType"/>
                </Record>
            </Collection>
        </PropertyValue>
    </Record>
</Annotation>
```

Run `run_manifest_validation` and `run_ui5_linter` again.

## 10. Test the app

1. The filter area shows the bar chart *Sales by Product Category* (e.g. *Servers*, *Notebooks*, *Flat Screen Monitors*).
2. Select one or more bars (e.g. *Servers* and *Notebooks*): chart and table in the content area change.
3. Open the value help of the visual filter, select e.g. *Flat Screen Monitors* in addition: the visual filter and the content area follow.

## 11. Deploy to the company sandbox

| Item | Value |
|---|---|
| BSP application | `ZUX403_ALPF` → `/sap/bc/ui5_ui5/sap/zux403_alpf/` |
| Package | `$ZCODE_UX403_UI` (local, **not** the abapGit package); no transport |
| Config | `ui5-deploy.yaml` (tracked, placeholders); real host and client in the untracked `ui5-deploy.personal.yaml` |

1. Create `ui5-deploy.personal.yaml`. The backend URL is the `url:` under `backend:` in `ui5.personal.yaml`, **not** the first `url:` (`https://ui5.sap.com`).
2. In `fiorielements-FE/`: `npm run deploy-test`, check the summary **including the target host**, then `npm run deploy`.
3. Test `/sap/bc/ui5_ui5/sap/zux403_alpf/index.html` in the sandbox.

## Continue on another computer

- **Git** has everything except personal values: clone or `git pull`, then `npm ci` in `fiorielements-FE/` (Node ≥ 22.13, see `.nvmrc`).
- **Recreate the untracked files:** `ui5.personal.yaml` and `ui5-deploy.personal.yaml`.
- **Mock preview** works everywhere: `npm run start-mock`. Live preview and deploy need the office network.

---

## Conventions Carried Over

| From Ex16 (`ux403-ex16-ContentArea`) | Here |
|---|---|
| SAP system is the source of truth for `src/`; never edit it by hand | same |
| `.abapgit.xml`: starting folder `/src/`, folder logic `PREFIX`, language `E` | copied, name changed |
| `*.pdf`, OS files, `*.personal.yaml`, `.vscode/` ignored | same `.gitignore` |
| Front end in `fiorielements-FE/`; placeholders in `ui5*.yaml`, real values in `*.personal.yaml` | same |
| `@UI.*` in metadata extensions, data and analytics annotations in the view | same; value lists for the visual filter local (see deviation) |
| Service registration as local object; deployment into `$ZCODE_UX403_UI` | same, BSP `ZUX403_ALPF` |
| README as status record; commit messages prefixed, e.g. `Ex17: …` | same |
| No system IDs, clients, user or host names in Git; Claude Code files local only | same |

One exercise per repository, so `main` is enough.

---

## Open Assumptions

- **Ex16 findings.** All open assumptions of Ex16 (cube fields, header annotations in the metadata extension, currency reference, keys in the query view, mock mode) apply here too. Take over whatever Ex16 resolved.
- **Value list on the query entity.** The course uses the query entity set itself as collection path for both value lists. Check that the value help returns distinct product categories and not one row per sales order item.
- **Namespace alias in `annotation.xml`.** The course target is `SAP.ZCDS_UX403_ALP_##Type/ProductCategory`; the generator may use another alias. Keep the generated one.
- **Mock mode.** The UI5 mock server does not aggregate; the visual filter may show one bar per row or no data in mock mode. Live preview is the reference.

---

## Course Errata

- None found so far. Task 2.1 still says *SAP Cloud Platform trial*; the current name is SAP BTP trial.
- Note, not an error: Task 2.3 uses a `ValueListParameterIn` and a `ValueListParameterOut` for `ProductCategory`; one `ValueListParameterInOut` would be equivalent. The course version is kept.

---

## Status

**Starter setup (15.12.2026)**

- ✅ repository created; conventions, `.abapgit.xml` and `.gitignore` copied from Ex16
- ✅ Claude Code files protected by local Git hooks
- ✅ backend source prepared (steps 2–3) and local annotations prepared (steps 8–9)
- ✅ names and app ID confirmed
- ✅ checklist *Before Scaffolding* completed
- ✅ backend objects created and activated (company sandbox)
- ✅ service registered as local object and verified
- ✅ backend pushed with abapGit
- ✅ Fiori Elements app generated, cleaned and validated
- ✅ visual filter and value help added and tested live
- ✅ deployed and tested in the sandbox (17.12.2026)

---

## Lessons Learned

*To be filled in during the exercise.* Carried over from Ex15 and Ex16:

- **npm scripts** run only inside `fiorielements-FE/`; the repository root has no `package.json`.
- **Stale `sap-iapp-state` links** cause *"Could not parse navigation variant from URL"*; open the app without the state parameter.
- **Deploy target:** the backend is the `url:` under `backend:`; check the target host in the `deploy-test` summary.
- **PowerShell may block `npm`** on Windows (*npm.ps1 is not digitally signed*, execution policy): call `npm.cmd` instead, e.g. `npm.cmd run start-mock`. Don't loosen the execution policy.
- **Generator 1.20.4 (OData V2 ALP, Ex16):** no `webapp/test/` folder (the scripts open the virtual `test/flp.html#app-preview`); `.vscode/launch.json` is written into the repository root; the app `.gitignore` lacks `*.personal.yaml`. Add `start-personal` and the deploy scripts with `ui5-deploy.personal.yaml`.
- **`ui5lint` asks for manifest version 2** (`no-outdated-manifest-version`): accepted in Ex15 and Ex16 for OData V2 Fiori Elements apps; no `ui5lint --fix`.
- **abapGit staging (Ex16):** if the service registration lands in the abapGit package, `SICF`, `IWSG` and a second `SUSH` are pushed, and the `SICF` file name contains system ID and client. Check the staging list before the first push and decide: `$TMP` (repository stays public) or keep it in the transport (repository private, as Ex16).
- **Empty ALP filter area (Ex16):** without `@UI.selectionField` or a visual filter the filter bar only shows *Adapt Filters* / *Go*.
- **Wrong floorplan from the generator (Ex17, 17.12.2026):** the app came out as a *List Report Page V2* (`sap.suite.ui.generic.template.ListReport`, `ResponsiveTable`, `@sap/generator-fiori:lrop`). All other files matched Ex16, so `manifest.json` was set to the Ex16 ALP block (`AnalyticalListPage`, `AnalyticalTable`, qualifier `Default`, auto hide, no smart variant management, single select, `archeType` `analytical`) instead of regenerating; template name in `.appGenInfo.json` and the app `README.md` adjusted. Check `sourceTemplate.id` (`…:alp`) right after generation.
- **No MCP function for value lists (Ex17):** for this OData V2 ALP, `fiori-mcp` `list_functionality` offers only manifest settings and V4 building blocks, nothing for `Common.ValueList`. Steps 8 and 9 were written directly into `webapp/annotations/annotation.xml`, checked against `search_docs` (*Enhancing ValueList Annotations with PresentationVariantQualifier to Enable Visual Filters*), then validated with `run_manifest_validation` and `run_ui5_linter`.
- **Live reload:** with `start-mock` or `start-personal` running, changes to `annotation.xml` show up in the browser without a restart.
- **Deploy without prompts:** `fiori deploy` waits for a confirmation, which a non-interactive shell cannot give; `npx fiori deploy --config ui5-deploy.personal.yaml --testMode true --yes` (then without `--testMode`) runs through. Credentials stored on the machine were used, so no login was asked. `localService/` is deployed too, as in Ex16 (the build uses `ui5.yaml` without excludes).

---

## Source

Exercise content based on *UX403, Unit 7, Solution 17: Create the Filter Area of an Analytical List Page*. The course material is not part of this repository.
