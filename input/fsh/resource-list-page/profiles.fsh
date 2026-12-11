// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Profile: ResourceListPage
Parent: PlanDefinition
Id: resource-list-page
Title: "Resource List Page"
Description: """
A resource list page of Beda EMR: a table of FHIR resources with filters, sorting, paging and actions.
It replaces the TypeScript props of the ResourceListPage and ResourceListPageContent uber components.

* `type` says how the list is shown: a page, content of another page, a dashboard card, or only the buttons of a detail page header.
* `relatedArtifact` links the page to its filter Questionnaire (`filters`), its columns ViewDefinition (`view`)
  and an optional summary ViewDefinition over the search Bundle (`report`).
* List Context declares the resources the host page passes in, such as the patient of a chart tab.
* The only root `action` is the list itself: its `input` is the search (resource type, x-fhir-query, default sort, page size)
  and, when the rows are a tree, how rows and their children are taken from the search Bundle.
* Child actions are the buttons. Each opens a Questionnaire, navigates to a route, or runs a named component.
  The Action Placement extension says where it is shown; without it, its `input` does: no input is a header action,
  an input of the listed resource type is a record action, an input of type Bundle is a batch action.
* Titles are translated with the standard translation extension on `title` and `action.title`.
"""
* insert BedaLicense
* url 1..1
* name 1..1
* type 1..1
* type from ResourceListPageTypeVS (required)
* useContext ^short = "Roles the page is for (code = usage-context-type#user, value = a User Role or a project role)"
* extension contains ListContext named context 0..*
* extension[context] ^short = "Resources the host page passes in, such as the patient of a chart tab"
* obeys rlp-2

* relatedArtifact ^slicing.discriminator.type = #value
* relatedArtifact ^slicing.discriminator.path = "label"
* relatedArtifact ^slicing.rules = #open
* relatedArtifact ^slicing.description = "Artifacts of the page, by label"
* relatedArtifact contains filters 0..1 and view 0..1 and report 0..1
* relatedArtifact[filters] ^short = "Filter Questionnaire (Resource List Filters); only for pages with filters"
* relatedArtifact[filters].label 1..1
* relatedArtifact[filters].label = "filters"
* relatedArtifact[filters].type = #depends-on
* relatedArtifact[filters].resource 1..1
* relatedArtifact[view] ^short = "Columns ViewDefinition (Resource List View) over the listed resource; required unless type = actions"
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
* action.input.type ^short = "Listed resource type (for type = actions: the page resource type)"
* action.input.extension contains $cqf-expression named query 0..1 and ResourceListRows named rows 0..1
* action.input.extension[query] ^short = "Search as x-fhir-query; renderer appends _sort, _count and _page. Required unless type = actions"
* action.input.extension[query].valueExpression.language = #application/x-fhir-query
* action.input.extension[rows] ^short = "Top-level rows and nested rows from the search Bundle, for trees such as locations and their rooms"
* action.input.sort ^short = "Default sort; path is a search parameter name"
* action.input.limit ^short = "Page size (_count)"
* action.definition[x] 0..0
* action.condition 0..0

* action.action ^short = "Header, record and batch actions"
* action.action obeys rlp-1 and rlp-3
* action.action.title 1..1
* action.action.extension contains
    ActionIcon named icon 0..1 and
    ActionPlacement named placement 0..1 and
    Component named component 0..1 and
    ActionOnSuccessRoute named onSuccessRoute 0..1 and
    ActionModalWidth named modalWidth 0..1
* action.action.extension[placement] ^short = "header | record | batch; overrides the placement that follows from input"
* action.action.extension[component] ^short = "Named component to run instead of a Questionnaire or a route, for example export-csv"
* action.action.extension[onSuccessRoute] ^short = "Route to open after the Questionnaire is saved, instead of reloading the list"
* action.action.extension[modalWidth] ^short = "Width of the Questionnaire modal"
* action.action.input ^short = "Data the action acts on: none (header), listed resource type (record) or Bundle (batch); with an expression, extra launch context"
* action.action.input.extension contains $cqf-expression named value 0..1 and LaunchContextName named name 0..1
* action.action.input.extension[value] ^short = "FHIRPath that computes an extra launch context resource"
* action.action.input.extension[value].valueExpression.language = #text/fhirpath
* action.action.input.extension[name] ^short = "Launch context name of the target Questionnaire; default: matched by resource type"
* action.action.definition[x] only canonical or uri
* action.action.definition[x] ^short = "Questionnaire to open (canonical) or route to navigate to (uri); absent for a component action"
* action.action.definitionUri.extension contains $cqf-expression named route 0..1
* action.action.definitionUri.extension[route] ^short = "FHIRPath that computes the route"
* action.action.definitionUri.extension[route].valueExpression.language = #text/fhirpath
* action.action.condition.kind = #applicability
* action.action.condition.expression 1..1
* action.action.condition.expression.language = #text/fhirpath
* action.action.action 0..0

Invariant: rlp-1
Description: "An action opens a Questionnaire (definitionCanonical), navigates to a route (definitionUri, as a value or a cqf-expression) or runs a component, exactly one of them"
Expression: "definition.exists() xor extension('https://emr-core.beda.software/StructureDefinition/component').exists()"
Severity: #error

Invariant: rlp-2
Description: "A page that is not only actions has a search query and a columns view"
Expression: "type.coding.where(code = 'actions').exists() or (relatedArtifact.where(label = 'view').exists() and action.input.extension('http://hl7.org/fhir/StructureDefinition/cqf-expression').exists())"
Severity: #error

Invariant: rlp-3
Description: "On success route and modal width apply only to an action that opens a Questionnaire"
Expression: "(extension('https://emr-core.beda.software/StructureDefinition/action-on-success-route').exists() or extension('https://emr-core.beda.software/StructureDefinition/action-modal-width').exists()) implies definition.ofType(canonical).exists()"
Severity: #error

Profile: ResourceListFilters
Parent: Questionnaire
Id: resource-list-filters
Title: "Resource List Filters"
Description: """
The filters of a resource list page. Only what filters use is allowed; a page without filters has no filter Questionnaire.

* Items are the filters. Placeholders are `entryFormat`, defaults are `initial` or `initialExpression`,
  role-specific filters use `enableWhenExpression`. A reference filter names its resource type with
  `referenceResource` and its displayed text with `choiceColumn`.
* The answers become a Parameters resource, `%filters`, used by the page query: every answered item gives
  one `parameter` with `name` = linkId and `value[x]` = the answer (groups are flattened, repeated answers give repeated parameters).
* The resources the host page passes in are declared by the page itself (List Context extension), not here;
  they are available as variables in the filter expressions too.
"""
* insert BedaLicense
* url 1..1
* name 1..1
* modifierExtension 0..0
* extension 0..0
* derivedFrom 0..0
* subjectType 0..0
* approvalDate 0..0
* lastReviewDate 0..0
* effectivePeriod 0..0
* code 0..0

* item obeys rlf-1
* item.modifierExtension 0..0
* item.extension ^slicing.discriminator.type = #value
* item.extension ^slicing.discriminator.path = "url"
* item.extension ^slicing.rules = #closed
* item.extension contains
    http://hl7.org/fhir/StructureDefinition/entryFormat named entryFormat 0..1 and
    http://hl7.org/fhir/StructureDefinition/questionnaire-referenceResource named referenceResource 0..* and
    http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-choiceColumn named choiceColumn 0..* and
    http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-initialExpression named initialExpression 0..1 and
    http://hl7.org/fhir/uv/sdc/StructureDefinition/sdc-questionnaire-enableWhenExpression named enableWhenExpression 0..1
* item.extension[entryFormat] ^short = "Placeholder"
* item.extension[referenceResource] ^short = "Resource type of a reference filter"
* item.extension[choiceColumn] ^short = "Displayed text of a reference filter option"
* item.extension[initialExpression] ^short = "Default value"
* item.extension[enableWhenExpression] ^short = "Show the filter only when true, for example for some roles"
* item.definition 0..0
* item.code 0..0
* item.prefix 0..0
* item.enableWhen 0..0
* item.enableBehavior 0..0
* item.required 0..0
* item.readOnly 0..0
* item.maxLength 0..0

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
* `description` is the column title; `title:{language}` tags translate it.
* Column `tag`s carry rendering hints from the Resource List Column Tag code system: `itemControl`, `width`, `sort`, `filter`,
  `hidden`, `valueSet` and `title:{language}`.
* The same profile describes the report: a view with `resource` = Bundle, evaluated once over the search Bundle.

These views are evaluated by the EMR client with full FHIRPath and the page variables, which is more than SQL on FHIR allows
(`resolve()`, `%bundle`, `|`, `&`, `iif`). They are not meant for a SQL on FHIR runner: a server that keeps ViewDefinitions in a
registry (for example Aidbox, for reports) must not materialize or `$run` them. Keep report views and list views apart.
"""
* insert BedaLicense
* url 1..1
* name 1..1
* select.column obeys rlv-2
* select.column.description 1..1
* select.column.description ^short = "Column title"
* select.column.tag obeys rlv-1

Invariant: rlv-1
Description: "Tag name is one of itemControl, width, sort, filter, hidden, valueSet or title:{language}"
Expression: "name in ('itemControl' | 'width' | 'sort' | 'filter' | 'hidden' | 'valueSet') or name.startsWith('title:')"
Severity: #error

Invariant: rlv-2
Description: "A status-tag column names the ValueSet of its codes in a valueSet tag"
Expression: "tag.where(name = 'itemControl' and value = 'status-tag').exists() implies tag.where(name = 'valueSet').exists()"
Severity: #error
