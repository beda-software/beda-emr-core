// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Profile: ResourceDetailPage
Parent: Composition
Id: resource-detail-page
Title: "Resource Detail Page"
Description: """
A resource detail page of Beda EMR: the page of one resource, such as the patient chart, with a header, tabs and
dashboard widgets. It replaces the TypeScript props of the ResourceDetailPage uber component and the patient dashboard
configuration.

The Composition is a definition of the page, not a document about a subject: it has no `subject`, and the resource
the page shows is named by the Page Subject extension. Sections are the elements of the page, their `code` is the kind
of element. The page arranges other definitions rather than repeating them: lists, cards and buttons are
Resource List Pages, statuses are ValueSets, forms are Questionnaires opened by actions.

Composition has no canonical URL in FHIR R4, so a page is identified by `identifier` (system
`https://emr-core.beda.software/resource-detail-page`, value = the page id).
"""
* insert BedaLicense
* extension contains PageSubject named subject 1..1 and PageVariable named variable 0..*
* extension[subject] ^short = "The resource the page shows, read by the id in the route"
* extension[variable] ^short = "Values for the whole page, for example a search for the next appointment"
* identifier 1..1
* identifier.system 1..1
* identifier.system = "https://emr-core.beda.software/resource-detail-page"
* identifier.value 1..1
* identifier ^short = "Identifies the page; Composition has no canonical URL in R4"
* type = PageElementCS#page
* type ^short = "Always page: tells page definitions apart from clinical Compositions"
* subject 0..0
* encounter 0..0
* attester 0..0
* event 0..0
* author ^short = "Who maintains the page definition"
* title ^short = "Name of the page definition; the title shown is a title section"

* section 1..*
* section obeys rdp-1 and rdp-2 and rdp-3 and rdp-4 and rdp-5
* section.code 1..1
* section.code from PageSectionVS (required)
* section.code ^short = "Kind of element: header, tab, area, card, list, component and so on"
* section.title ^short = "Shown title: tab label, card or banner title; translated with the translation extension"
* section.text ^short = "What the element is for (a section needs text or subsections); the message of a banner"
* section.extension contains
    SectionPath named path 0..1 and
    SectionCondition named condition 0..1 and
    SectionValue named value 0..1 and
    SectionArtifact named artifact 0..1 and
    Component named component 0..1 and
    PageVariable named variable 0..*
* section.entry 0..0
* section.mode 0..0
* section.orderedBy 0..0
* section.focus 0..0

Invariant: rdp-1
Description: "A tab or a route has a path"
Expression: "code.coding.where(code = 'tab' or code = 'route').exists() implies extension('https://emr-core.beda.software/StructureDefinition/section-path').exists()"
Severity: #error

Invariant: rdp-2
Description: "A list, card, actions or status section names its definition in Section Artifact"
Expression: "code.coding.where(code in ('list' | 'card' | 'actions' | 'status')).exists() implies extension('https://emr-core.beda.software/StructureDefinition/section-artifact').exists()"
Severity: #error

Invariant: rdp-3
Description: "A component section names its component"
Expression: "code.coding.where(code = 'component').exists() implies extension('https://emr-core.beda.software/StructureDefinition/component').exists()"
Severity: #error

Invariant: rdp-4
Description: "A title, text or status section computes its value"
Expression: "code.coding.where(code in ('title' | 'text' | 'status')).exists() implies extension('https://emr-core.beda.software/StructureDefinition/section-value').exists()"
Severity: #error

Invariant: rdp-5
Description: "A tab has a title and content: a list, a component or subsections"
Expression: "code.coding.where(code = 'tab').exists() implies (title.exists() and (extension('https://emr-core.beda.software/StructureDefinition/section-artifact').exists() or extension('https://emr-core.beda.software/StructureDefinition/component').exists() or section.exists()))"
Severity: #error
