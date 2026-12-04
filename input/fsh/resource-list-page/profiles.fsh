Profile: ResourceListPage
Parent: PlanDefinition
Id: resource-list-page
Title: "Resource List Page"
Description: """
A resource list page of Beda EMR: a table of FHIR resources with filters, sorting, paging and actions.
It replaces the TypeScript props of the ResourceListPage and ResourceListPageContent uber components.

* `relatedArtifact` links the page to its filter Questionnaire (`filters`), its columns ViewDefinition (`view`)
  and an optional summary ViewDefinition over the search Bundle (`report`).
* The only root `action` is the list itself: its `input` is the search (resource type, x-fhir-query, default sort, page size).
* Child actions are the buttons. Their `input` says where they are shown: no input is a header action,
  an input of the listed resource type is a record action, an input of type Bundle is a batch action.
"""
* url 1..1
* name 1..1
* type 1..1
* type from ResourceListPageTypeVS (required)
* useContext ^short = "Roles the page is for (code = usage-context-type#user, value = a User Role)"

* relatedArtifact ^slicing.discriminator.type = #value
* relatedArtifact ^slicing.discriminator.path = "label"
* relatedArtifact ^slicing.rules = #open
* relatedArtifact ^slicing.description = "Artifacts of the page, by label"
* relatedArtifact contains filters 0..1 and view 1..1 and report 0..1
* relatedArtifact[filters] ^short = "Filter Questionnaire (Resource List Filters); also declares the page launch context"
* relatedArtifact[filters].label 1..1
* relatedArtifact[filters].label = "filters"
* relatedArtifact[filters].type = #depends-on
* relatedArtifact[filters].resource 1..1
* relatedArtifact[view] ^short = "Columns ViewDefinition (Resource List View) over the listed resource"
* relatedArtifact[view].label 1..1
* relatedArtifact[view].label = "view"
* relatedArtifact[view].type = #depends-on
* relatedArtifact[view].resource 1..1
* relatedArtifact[report] ^short = "Summary ViewDefinition (Resource List View) over the search Bundle, shown above the table"
* relatedArtifact[report].label 1..1
* relatedArtifact[report].label = "report"
* relatedArtifact[report].type = #depends-on
* relatedArtifact[report].resource 1..1

* action 1..1
* action ^short = "The list"
* action.input 1..1
* action.input ^short = "The search"
* action.input.type ^short = "Listed resource type"
* action.input.extension contains $cqf-expression named query 1..1
* action.input.extension[query] ^short = "Search as x-fhir-query; renderer appends _sort, _count and _page"
* action.input.extension[query].valueExpression.language = #application/x-fhir-query
* action.input.sort ^short = "Default sort; path is a search parameter name"
* action.input.limit ^short = "Page size (_count)"
* action.definition[x] 0..0
* action.condition 0..0

* action.action ^short = "Header, record and batch actions"
* action.action obeys rlp-1
* action.action.title 1..1
* action.action.extension contains ActionIcon named icon 0..1
* action.action.input ^short = "Data the action acts on: none (header), listed resource type (record) or Bundle (batch); with an expression, extra launch context"
* action.action.input.extension contains $cqf-expression named value 0..1
* action.action.input.extension[value] ^short = "FHIRPath that computes an extra launch context resource"
* action.action.input.extension[value].valueExpression.language = #text/fhirpath
* action.action.definition[x] only canonical or uri
* action.action.definition[x] ^short = "Questionnaire to open (canonical) or route to navigate to (uri)"
* action.action.definitionUri.extension contains $cqf-expression named route 0..1
* action.action.definitionUri.extension[route] ^short = "FHIRPath that computes the route"
* action.action.definitionUri.extension[route].valueExpression.language = #text/fhirpath
* action.action.condition.kind = #applicability
* action.action.condition.expression 1..1
* action.action.condition.expression.language = #text/fhirpath
* action.action.action 0..0

Invariant: rlp-1
Description: "An action either opens a Questionnaire (definitionCanonical) or navigates to a route (definitionUri, as a value or a cqf-expression)"
Expression: "definition.exists()"
Severity: #error

Profile: ResourceListFilters
Parent: BedaEMRQuestionnaire
Id: resource-list-filters
Title: "Resource List Filters"
Description: """
The filters of a resource list page and the context the page needs.

* Items are the filters. Placeholders are `entryFormat`, defaults are `initial` or `initialExpression`,
  role-specific filters use `enableWhenExpression`.
* The answers become a Parameters resource, `%filters`, used by the page query: every answered item gives
  one `parameter` with `name` = linkId and `value[x]` = the answer (groups are flattened, repeated answers give repeated parameters).
* `launchContext` declares the resources the host page passes in (for example the patient of a chart tab);
  they are available as variables in the query, the columns and the actions.
"""
* url 1..1
* name 1..1
* item obeys rlf-1

Invariant: rlf-1
Description: "A filter is a group, string, choice, open-choice, reference, date, dateTime, boolean, integer or decimal item"
Expression: "type in ('group' | 'string' | 'choice' | 'open-choice' | 'reference' | 'date' | 'dateTime' | 'boolean' | 'integer' | 'decimal')"
Severity: #error

Profile: ResourceListView
Parent: $ViewDefinition
Id: resource-list-view
Title: "Resource List View"
Description: """
The columns of a resource list page.

* Each row is the listed resource (or each `forEach` element). Paths are FHIRPath; besides the row they can use
  `%bundle` (the search Bundle, for `resolve()` of included resources) and the page variables.
* `description` is the column title.
* Column `tag`s carry rendering hints from the Resource List Column Tag code system: `itemControl`, `width`, `sort`, `filter`.
* The same profile describes the report: a view with `resource` = Bundle, evaluated once over the search Bundle.
"""
* url 1..1
* name 1..1
* select.column.description 1..1
* select.column.description ^short = "Column title"
* select.column.tag obeys rlv-1

Invariant: rlv-1
Description: "Tag name is one of itemControl, width, sort, filter"
Expression: "name in ('itemControl' | 'width' | 'sort' | 'filter')"
Severity: #error
