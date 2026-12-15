// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Extension: ActionIcon
Id: action-icon
Title: "Action Icon"
Description: "Icon shown on the button of a resource list page action, or next to an App Menu entry."
Context: PlanDefinition.action, PlanDefinition.action.action, List.entry
* insert BedaLicense
* value[x] only code
* valueCode 1..1
* valueCode from ActionIconVS (extensible)

Extension: ActionPlacement
Id: action-placement
Title: "Action Placement"
Description: """
Where an action of a resource list page is shown: in the header, on each row or as a batch action for the selected rows.
Without it the placement follows from the action `input` (none: header, listed resource type: record, Bundle: batch).
Use it when that is ambiguous, for example a header action that passes a computed resource of the listed type.
"""
Context: PlanDefinition.action.action
* insert BedaLicense
* value[x] only code
* valueCode 1..1
* valueCode from ActionPlacementVS (required)

Extension: Component
Id: component
Title: "Component"
Description: """
A named component of the renderer, for what FHIR resources do not describe: a button with its own behaviour (file download,
preview, a copy of a resource), a widget of a detail page, a nested route. Codes come from the Component code system
(components every renderer provides) or from a code system of the project (components the project registers in its renderer).
"""
Context: PlanDefinition.action.action, Composition.section, List.entry
* insert BedaLicense
* value[x] only code
* valueCode 1..1
* valueCode from ComponentVS (extensible)

Extension: ActionOnSuccessRoute
Id: action-on-success-route
Title: "Action On Success Route"
Description: """
Route to navigate to after the Questionnaire of an action is saved, instead of reloading the list.
FHIRPath; besides the page variables it can use `%questionnaireResponse` (the saved response) and `%extracted`
(the transaction-response Bundle of the extraction, when the Questionnaire has a mapping).
"""
Context: PlanDefinition.action.action
* insert BedaLicense
* value[x] only Expression
* valueExpression 1..1
* valueExpression.language = #text/fhirpath
* valueExpression.expression 1..1

Extension: ActionModalWidth
Id: action-modal-width
Title: "Action Modal Width"
Description: "Width of the modal that shows the Questionnaire of an action, as a CSS length, for example 760px."
Context: PlanDefinition.action.action
* insert BedaLicense
* value[x] only string
* valueString 1..1

Extension: ListContext
Id: list-context
Title: "List Context"
Description: """
A resource the host page passes to a resource list page, such as the patient of a chart tab, the encounter of an
encounter page or the invoice of an invoice page. It is available as `%{name}` in the query, the columns and the actions,
and is passed on to the Questionnaires the actions open. A detail page passes its subject and every page variable
whose name matches a declared context. Same shape as the SDC launchContext extension of a Questionnaire.
"""
Context: PlanDefinition
* insert BedaLicense
* extension contains name 1..1 and type 1..1 and description 0..1
* extension[name].value[x] only Coding
* extension[name].valueCoding from http://hl7.org/fhir/uv/sdc/ValueSet/launchContext (extensible)
* extension[name] ^short = "Variable name, for example patient"
* extension[type].value[x] only code
* extension[type].valueCode from http://hl7.org/fhir/ValueSet/resource-types (required)
* extension[type] ^short = "Resource type"
* extension[description].value[x] only string
* extension[description] ^short = "What the page uses it for"

Extension: LaunchContextName
Id: launch-context-name
Title: "Launch Context Name"
Description: """
Name of the launch context under which an action input is passed to the target Questionnaire.
Without it, input resources are matched to the launch context of the Questionnaire by resource type, which is not
enough when the Questionnaire takes two resources of the same type or a resource it names differently.
"""
Context: PlanDefinition.action.action.input
* insert BedaLicense
* value[x] only Coding
* valueCoding 1..1
* valueCoding from http://hl7.org/fhir/uv/sdc/ValueSet/launchContext (extensible)

Extension: ResourceListRows
Id: resource-list-rows
Title: "Resource List Rows"
Description: """
Rows of the table when they are not simply the resources the search matched. FHIRPath over `%bundle`, the search Bundle.

* `primary`: the top-level rows. Default: `%bundle.entry.where(search.mode = 'match').resource`.
* `children`: the nested rows of a row, evaluated with the row as `%resource`, for example the rooms of a location
  (`%bundle.entry.resource.ofType(Location).where(partOf.reference = 'Location/' + %resource.id)`).
"""
Context: PlanDefinition.action.input
* insert BedaLicense
* extension contains primary 0..1 and children 0..1
* extension[primary].value[x] only Expression
* extension[primary].valueExpression.language = #text/fhirpath
* extension[children].value[x] only Expression
* extension[children].valueExpression.language = #text/fhirpath

Extension: DisplayColor
Id: display-color
Title: "Display Color"
Description: """
Color of a code shown as a tag or badge, for example a status. A preset color of the renderer
(success, processing, warning, error, default) or a CSS color.
"""
Context: ValueSet.compose.include.concept, CodeSystem.concept
* insert BedaLicense
* value[x] only string
* valueString 1..1
