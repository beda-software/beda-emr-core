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

Every list of Beda EMR is an example:

| Source | Page |
|---|---|
| `containers/PatientList` | [Patient list](PlanDefinition-patient-list.html), [Patient list (practitioner)](PlanDefinition-patient-list-practitioner.html) |
| `containers/EncounterList` | [Encounter list](PlanDefinition-encounter-list.html) |
| `containers/InvoiceList` | [Invoice list](PlanDefinition-invoice-list.html) |
| `containers/InvoiceDetails` | [Invoice details](PlanDefinition-invoice-details.html) |
| `containers/PractitionerList` | [Practitioner list](PlanDefinition-practitioner-list.html) |
| `containers/HealthcareServiceList` | [Healthcare service list](PlanDefinition-healthcare-service-list.html) |
| `containers/QuestionnaireList` | [Questionnaire list](PlanDefinition-questionnaire-list.html) |
| `containers/FormList` | [Forms library](PlanDefinition-form-list.html) |
| `containers/Prescriptions` | [Prescriptions](PlanDefinition-prescriptions.html) |
| `containers/MedicationManagement` | [Medication list](PlanDefinition-medication-management.html) |
| `containers/MedicationManagementDetail` | [Medication batches](PlanDefinition-medication-batches.html) |
| `components/PatientEncounter` | [Patient encounters](PlanDefinition-patient-encounters.html) |
| `containers/PatientDetails/new.tsx` | [Patient encounters (new patient details)](PlanDefinition-patient-encounters-new.html) |
| `containers/MagicSearchPage` | [Magic search result](PlanDefinition-magic-search-example.html) (generated at runtime) |
| `containers/AIChart/AIChartResourceList.tsx` | [AI Chart widget](PlanDefinition-ai-chart-blood-pressure.html) (generated at runtime) |
