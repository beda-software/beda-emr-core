// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Extension: PageSubject
Id: page-subject
Title: "Page Subject"
Description: """
The resource a detail page is about. The renderer reads `{type}/{id}` with the id from the route and makes it
available as `%resource` and as `%{name}`, for example `%patient`.
"""
Context: Composition
* insert BedaLicense
* extension contains name 1..1 and type 1..1
* extension[name].value[x] only Coding
* extension[name].valueCoding from http://hl7.org/fhir/uv/sdc/ValueSet/launchContext (extensible)
* extension[name] ^short = "Variable and launch context name, for example patient"
* extension[type].value[x] only code
* extension[type].valueCode from http://hl7.org/fhir/ValueSet/resource-types (required)
* extension[type] ^short = "Resource type"

Extension: PageVariable
Id: page-variable
Title: "Page Variable"
Description: """
A named value computed for the page or a section, like the SDC variable extension of a Questionnaire.
`text/fhirpath` gives a value; `application/x-fhir-query` runs a search and gives its Bundle.
Variables are evaluated in order and can use the page subject and earlier variables. A variable of a section is
visible in that section and its subsections. Embedded lists get every variable whose name matches a launch context
of their filter Questionnaire.
"""
Context: Composition, Composition.section
* insert BedaLicense
* value[x] only Expression
* valueExpression 1..1
* valueExpression.name 1..1
* valueExpression.language from PageVariableLanguageVS (required)

ValueSet: PageVariableLanguageVS
Id: page-variable-language
Title: "Page Variable Language"
Description: "Languages of a page variable: FHIRPath or an x-fhir-query search."
* insert BedaLicense
* ^experimental = false
* urn:ietf:bcp:13#text/fhirpath
* urn:ietf:bcp:13#application/x-fhir-query

Extension: SectionPath
Id: section-path
Title: "Section Path"
Description: "Route path of a tab or a nested route, relative to the page, for example encounters or :encounterId. The first tab is also shown when the route names no tab."
Context: Composition.section
* insert BedaLicense
* value[x] only string
* valueString 1..1

Extension: SectionCondition
Id: section-condition
Title: "Section Condition"
Description: "FHIRPath: the section is shown only when true, for example a banner for an archived record or a tab for some roles (%role)."
Context: Composition.section
* insert BedaLicense
* value[x] only Expression
* valueExpression 1..1
* valueExpression.language = #text/fhirpath

Extension: SectionValue
Id: section-value
Title: "Section Value"
Description: "FHIRPath that computes what a title, text or status section shows."
Context: Composition.section
* insert BedaLicense
* value[x] only Expression
* valueExpression 1..1
* valueExpression.language = #text/fhirpath

Extension: SectionArtifact
Id: section-artifact
Title: "Section Artifact"
Description: """
The definition a section shows: a Resource List Page (type content for a list, card for a card, actions for buttons)
or, for a status section, the ValueSet with the labels and colors of its codes.
"""
Context: Composition.section
* insert BedaLicense
* value[x] only canonical
* valueCanonical 1..1
