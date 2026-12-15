// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Profile: AppMenu
Parent: List
Id: app-menu
Title: "App Menu"
Description: """
The menu of Beda EMR for one or more roles: the screens a user of the role sees in the menu, and the routes of the
application. It replaces the TypeScript menu layout and route table of the application.

Entries are in menu order. Each entry has a route and one target: a Resource List Page (`item.reference`
`PlanDefinition/{id}`), a Resource Detail Page (`item.identifier`, Composition has no canonical URL in R4) or a
component of the renderer (Component extension, `item` carries only the label). Entries flagged `hidden` are routes only,
such as the detail page of a list.
"""
* insert BedaLicense
* extension contains MenuUseContext named useContext 1..*
* extension[useContext] ^short = "The roles the menu is for"
* status = #current
* mode = #working
* title 1..1
* title ^short = "Name of the menu; translated with the translation extension"
* code 1..1
* code = AppElementCS#menu
* code ^short = "Always menu: tells menus apart from other Lists"
* subject 0..0
* encounter 0..0
* source 0..0
* orderedBy 0..0
* emptyReason 0..0
* entry 1..*
* entry obeys am-1 and am-2 and am-3 and am-4
* entry ^short = "Menu items and routes, in menu order"
* entry.extension contains
    ScreenRoute named route 1..1 and
    ActionIcon named icon 0..1 and
    Component named component 0..1
* entry.extension[route] ^short = "Route pattern, for example /patients or /patients/:id"
* entry.extension[icon] ^short = "Menu icon"
* entry.extension[component] ^short = "A screen the renderer provides, or a placeholder"
* entry.flag from AppMenuEntryFlagVS (required)
* entry.flag ^short = "hidden: a route only, not shown in the menu"
* entry.deleted 0..0
* entry.date 0..0
* entry.item ^short = "The page: PlanDefinition/{id} (list) or identifier (detail); display is the menu label"
* entry.item.display ^short = "Menu label; translated with the translation extension"

Invariant: am-1
Description: "An entry has exactly one target: a list page reference, a detail page identifier or a component"
Severity: #error
Expression: "(item.reference.exists().toInteger() + item.identifier.exists().toInteger() + extension('https://emr-core.beda.software/StructureDefinition/component').exists().toInteger()) = 1"

Invariant: am-2
Description: "An entry shown in the menu has a label and an icon"
Severity: #error
Expression: "flag.coding.where(system = 'https://emr-core.beda.software/CodeSystem/app-menu-entry-flag' and code = 'hidden').exists() or (item.display.exists() and extension('https://emr-core.beda.software/StructureDefinition/action-icon').exists())"

Invariant: am-3
Description: "A detail page route has exactly one parameter, the id of the page subject"
Severity: #error
Expression: "item.identifier.exists() implies extension('https://emr-core.beda.software/StructureDefinition/screen-route').value.matches('^[^:]*:[A-Za-z][A-Za-z0-9_]*(/[^:]*)?$')"

Invariant: am-4
Description: "A list page is referenced as PlanDefinition/{id}"
Severity: #error
Expression: "item.reference.exists() implies item.reference.startsWith('PlanDefinition/')"
