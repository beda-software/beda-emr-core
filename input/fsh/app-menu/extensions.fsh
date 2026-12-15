// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Extension: MenuUseContext
Id: menu-use-context
Title: "Menu Use Context"
Description: """
The role an App Menu is for, like `PlanDefinition.useContext` of a Resource List Page: code
`usage-context-type#user` and the role as `valueCodeableConcept`. List has no `useContext` in FHIR R4.
A menu with several of them serves several roles.
"""
Context: List
* insert BedaLicense
* value[x] only UsageContext
* valueUsageContext 1..1
* valueUsageContext.code = $usage-context-type#user
* valueUsageContext.value[x] only CodeableConcept

Extension: ScreenRoute
Id: screen-route
Title: "Screen Route"
Description: """
Route pattern of an App Menu entry, for example `/patients` or `/patients/:id`. A detail page route has exactly one
parameter (`:id`), the id of the page subject. The renderer appends `/*` to detail page routes for their tabs.
"""
Context: List.entry
* insert BedaLicense
* value[x] only string
* valueString 1..1
