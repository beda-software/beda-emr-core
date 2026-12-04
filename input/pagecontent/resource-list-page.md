Beda EMR shows most of its lists with two uber components: `ResourceListPage` (a page with a header) and `ResourceListPageContent` (the same list embedded into another page, for example a patient chart tab). This guide defines those lists with FHIR resources instead of TypeScript.

### Artifacts of a page

A page is three canonical resources, linked by URL:

| Resource | Profile | Defines |
|---|---|---|
| PlanDefinition | [Resource List Page](StructureDefinition-resource-list-page.html) | The page: title, roles, search, sort, page size and actions |
| Questionnaire | [Resource List Filters](StructureDefinition-resource-list-filters.html) | Filters, and the context the page needs from its host |
| ViewDefinition (SQL on FHIR) | [Resource List View](StructureDefinition-resource-list-view.html) | Columns; a second view over the search Bundle is the report above the table |

The PlanDefinition points to the others with `relatedArtifact` labelled `filters`, `view` and `report`. A filter Questionnaire or a view can be shared by several pages: both patient lists use one filter Questionnaire, the questionnaire list and the forms library use one view.

`PlanDefinition.type` is `page` for `ResourceListPage` and `content` for `ResourceListPageContent`. `useContext` with code `user` chooses the page for a [user role](CodeSystem-user-role.html): the practitioner patient list lists Consents, the other roles list Patients.

### Search

The single root action is the list. Its `input` is the search:

* `type`: the listed resource type;
* `cqf-expression` (`application/x-fhir-query`): the query with includes, fixed parameters and filters;
* `sort`: the default sort, `path` is a search parameter name;
* `limit`: the page size.

The renderer appends `_sort` (the default sort or the column the user sorted by), `_count` and `_page` to the query and evaluates it again whenever the filters, the sort or the page change.

Embedded FHIRPath (`{{ }}`) follows SDC x-fhir-query, with two rules for filters:

* if an embedded expression is empty, the search parameter is left out, so an empty filter does not filter;
* if it returns several values, the parameter is repeated, so they are combined with AND (a name split by spaces). Use `.join(',')` for OR.

### Filters

Filters are the items of the filter Questionnaire: `string`, `choice` (`answerOption` or `answerValueSet`), `reference` (`questionnaire-referenceResource` and `sdc-questionnaire-choiceColumn`), `date` and so on. Placeholders are `entryFormat`, defaults are `initial` or `initialExpression`, a filter for some roles only has `enableWhenExpression`.

The answers become a Parameters resource available as `%filters`: every answered item gives one `parameter` with `name` = `linkId` and `value[x]` = the answer. Groups are flattened, repeated answers give repeated parameters. A query reads a filter with `%filters.parameter.where(name='status').value`. Parameters can also be stored or put into a URL to open a page with filters applied.

Filters are shown in the search bar. A column tag `filter` with a filter `linkId` also shows that filter in the column header.

The `launchContext` of the filter Questionnaire declares the resources the host passes in, such as the chart patient (`%patient`). A page without filters that needs context has a filter Questionnaire without items.

### Columns

Columns are a ViewDefinition over the listed resource type. Each column `path` is evaluated on the row; `forEach` makes rows of repeating elements, such as invoice line items. Besides the row, paths can use `%resource` (the row resource), `%bundle` (the search Bundle, `resolve()` finds included resources in it) and the page variables. `description` is the column title.

Values are rendered by their FHIR type: HumanName, Period, date, Money, CodeableConcept and so on. Column tags from [Resource List Column Tag](CodeSystem-resource-list-column-tag.html) add rendering hints:

| Tag | Value |
|---|---|
| `itemControl` | A widget from [Resource List Column Control](CodeSystem-resource-list-column-control.html), for values the type does not describe |
| `width` | CSS width, for example `220px` or `15%` |
| `sort` | The search parameter for sorting by this column |
| `filter` | The `linkId` of a filter shown in this column header |

The report is a ViewDefinition with `resource` = `Bundle`, evaluated once over the search Bundle; each column is one title and value above the table.

### Actions

Child actions of the list are buttons. What an action does:

* `definitionCanonical`: opens the Questionnaire in a modal and reloads the list after it is saved;
* `definitionUri`: navigates to the route, either fixed or computed by a `cqf-expression`. An absolute URL opens outside the EMR.

Where an action is shown follows from its `input`:

| `input` | Placement | Launch context |
|---|---|---|
| none | Header | Page context |
| listed resource type | Each row | Page context and the row |
| `Bundle` | Batch actions for selected rows | Page context and the selected rows |

An `input` with a `cqf-expression` adds a computed launch context resource, for example the Medication of a prescription. Launch context resources are matched to the launch context of the target Questionnaire by resource type. `condition` (`applicability`) hides an action for a role or a row, and the [Action Icon](StructureDefinition-action-icon.html) extension sets the button icon.

### Variables

| Variable | Value |
|---|---|
| `%filters` | Parameters with the filter values |
| `%resource` | The row resource (columns, record actions) |
| `%bundle` | The search Bundle |
| `%user`, `%role`, `%practitioner` | The current user, their role code and practitioner |
| launch context names | Resources passed by the host page, for example `%patient` |
| configuration values | App configuration, for example `%sdcIdeUrl` |

### Examples

Every list of Beda EMR is an example. Magic search and AI Chart pages are generated at runtime; their examples show what a generated page looks like:

| Source | Page (PlanDefinition) | Filters (Questionnaire) | Columns (ViewDefinition) | Report (ViewDefinition) |
|---|---|---|---|---|
| `containers/PatientList` | [Patient list](PlanDefinition-patient-list.html) | [Patient list filters](Questionnaire-patient-list-filters.html) | [Patient list columns](Binary-patient-list-view.html) |  |
| `containers/PatientList` | [Patient list (practitioner)](PlanDefinition-patient-list-practitioner.html) | [Patient list filters](Questionnaire-patient-list-filters.html) | [Patient list columns (Consent)](Binary-patient-list-consent-view.html) |  |
| `containers/EncounterList` | [Encounter list](PlanDefinition-encounter-list.html) | [Encounter list filters](Questionnaire-encounter-list-filters.html) | [Encounter list columns](Binary-encounter-list-view.html) |  |
| `containers/InvoiceList` | Invoice list (excluded) | [Invoice list filters](Questionnaire-invoice-list-filters.html) | [Invoice list columns](Binary-invoice-list-view.html) |  |
| `containers/InvoiceDetails` | Invoice details (excluded) | [Invoice details context](Questionnaire-invoice-details-context.html) | [Invoice line item columns](Binary-invoice-details-view.html) | [Invoice details report](Binary-invoice-details-report.html) |
| `containers/PractitionerList` | [Practitioner list](PlanDefinition-practitioner-list.html) | [Practitioner list filters](Questionnaire-practitioner-list-filters.html) | [Practitioner list columns](Binary-practitioner-list-view.html) |  |
| `containers/HealthcareServiceList` | [Healthcare service list](PlanDefinition-healthcare-service-list.html) | [Healthcare service list filters](Questionnaire-healthcare-service-list-filters.html) | [Healthcare service list columns](Binary-healthcare-service-list-view.html) |  |
| `containers/QuestionnaireList` | [Questionnaire list](PlanDefinition-questionnaire-list.html) | [Questionnaire list filters](Questionnaire-questionnaire-list-filters.html) | [Questionnaire list columns](Binary-questionnaire-list-view.html) |  |
| `containers/FormList` | [Forms library](PlanDefinition-form-list.html) | [Forms library filters](Questionnaire-form-list-filters.html) | [Questionnaire list columns](Binary-questionnaire-list-view.html) |  |
| `containers/Prescriptions` | [Prescriptions](PlanDefinition-prescriptions.html) | [Prescriptions filters](Questionnaire-prescriptions-filters.html) | [Prescriptions columns](Binary-prescriptions-view.html) |  |
| `containers/MedicationManagement` | Medication list (excluded) | [Medication list filters](Questionnaire-medication-management-filters.html) | [Medication list columns](Binary-medication-management-view.html) |  |
| `containers/MedicationManagementDetail` | [Medication batches](PlanDefinition-medication-batches.html) | [Medication batches context](Questionnaire-medication-batches-context.html) | [Medication batch columns](Binary-medication-batches-view.html) | [Medication batches report](Binary-medication-batches-report.html) |
| `components/PatientEncounter` | [Patient encounters](PlanDefinition-patient-encounters.html) | [Patient encounters context](Questionnaire-patient-encounters-context.html) | [Patient encounters columns](Binary-patient-encounters-view.html) |  |
| `containers/PatientDetails/new.tsx` | [Patient encounters (new patient details)](PlanDefinition-patient-encounters-new.html) | [Patient encounters filters (new patient details)](Questionnaire-patient-encounters-new-filters.html) | [Patient encounters columns (new patient details)](Binary-patient-encounters-new-view.html) | [Patient encounters report (new patient details)](Binary-patient-encounters-new-report.html) |
| `containers/MagicSearchPage` | [Magic search result (generated example)](PlanDefinition-magic-search-example.html) |  | [Magic search columns (generated example)](Binary-magic-search-example-view.html) |  |
| `containers/AIChart/AIChartResourceList.tsx` | [AI Chart blood pressure widget (generated example)](PlanDefinition-ai-chart-blood-pressure.html) | [AI Chart widget context](Questionnaire-ai-chart-blood-pressure-context.html) | [AI Chart blood pressure columns (generated example)](Binary-ai-chart-blood-pressure-view.html) |  |

The Invoice list, Invoice details and Medication list pages are kept out of the build in `input/fsh-excluded`: the IG Publisher used by this guide fails to convert a PlanDefinition that lists Invoice or MedicationKnowledge. Their filter Questionnaires and views are included.
