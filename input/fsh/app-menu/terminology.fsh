// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

CodeSystem: AppElementCS
Id: app-element
Title: "App Element"
Description: "Elements of a Beda EMR application definition that are not pages, such as the menu of a role."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #menu "Menu" "An App Menu: the menu items and routes of the application for one or more roles (List.code)."

ValueSet: AppElementVS
Id: app-element
Title: "App Element Value Set"
Description: "Elements of a Beda EMR application definition."
* insert BedaLicense
* ^experimental = false
* include codes from system AppElementCS

CodeSystem: AppMenuEntryFlagCS
Id: app-menu-entry-flag
Title: "App Menu Entry Flag"
Description: "How an entry of an App Menu is used."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #hidden "Hidden" "A route only: the entry is not shown in the menu, for example the detail page of a list (/patients/:id)."

ValueSet: AppMenuEntryFlagVS
Id: app-menu-entry-flag
Title: "App Menu Entry Flag Value Set"
Description: "How an entry of an App Menu is used."
* insert BedaLicense
* ^experimental = false
* include codes from system AppMenuEntryFlagCS
