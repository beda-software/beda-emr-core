// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

CodeSystem: ResourceListPageTypeCS
Id: resource-list-page-type
Title: "Resource List Page Type"
Description: "How a resource list page is shown in Beda EMR."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #page "Page" "A standalone page with a header: title, header actions and search bar (ResourceListPage)."
* #content "Content" "A list embedded into another page, for example a tab of the patient chart (ResourceListPageContent)."
* #card "Card" "A list shown as a dashboard card of a detail page: a title, header actions and a small table, no search bar or paging."
* #actions "Actions" "Only buttons, for the header of a detail page: the root action input is the page resource, there is no search and no view."

ValueSet: ResourceListPageTypeVS
Id: resource-list-page-type
Title: "Resource List Page Type Value Set"
Description: "How a resource list page is shown in Beda EMR."
* insert BedaLicense
* ^experimental = false
* include codes from system ResourceListPageTypeCS

CodeSystem: ResourceListColumnTagCS
Id: resource-list-column-tag
Title: "Resource List Column Tag"
Description: "Names of ViewDefinition column tags that a resource list page renderer understands."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #itemControl "Item control" "Widget that renders the column value; the tag value is a code from the Resource List Column Control code system. Without it, the value is rendered by its FHIR type (HumanName, Period, date, dateTime, CodeableConcept, Reference and so on)."
* #width "Width" "Column width as a CSS length, for example 220px or 15%."
* #sort "Sort" "The column is sortable; the tag value is the search parameter used in _sort."
* #filter "Filter" "The filter with this linkId in the page's filter Questionnaire is also shown in the column header."
* #hidden "Hidden" "With value true the column is not shown until the user picks it. A page with a hidden column shows a column picker; the choice is kept per user and page URL."
* #valueSet "Value set" "Canonical URL of a ValueSet that gives the label (display, designations for other languages) and the color (Display Color extension) of each code of the column value. Used by the status-tag item control."
* #title "Title translation" "Column title in another language. The tag name is title:{language}, for example title:de; the value is the title."

ValueSet: ResourceListColumnTagVS
Id: resource-list-column-tag
Title: "Resource List Column Tag Value Set"
Description: "Names of ViewDefinition column tags that a resource list page renderer understands."
* insert BedaLicense
* ^experimental = false
* include codes from system ResourceListColumnTagCS

CodeSystem: ResourceListColumnControlCS
Id: resource-list-column-control
Title: "Resource List Column Control"
Description: "Widgets for ViewDefinition columns whose value can not be rendered by its FHIR type alone."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #encounter-status-badge "Encounter status badge" "Colored badge for Encounter.status."
* #invoice-status "Invoice status" "Humanized Invoice.status."
* #active-status "Active status" "Active or Inactive, for a boolean active flag."
* #money "Money" "A decimal amount formatted as money."
* #status-tag "Status tag" "A colored tag for a code: label and color come from the ValueSet of the column valueSet tag. Replaces a dedicated control per status type."

ValueSet: ResourceListColumnControlVS
Id: resource-list-column-control
Title: "Resource List Column Control Value Set"
Description: "Widgets for ViewDefinition columns whose value can not be rendered by its FHIR type alone."
* insert BedaLicense
* ^experimental = false
* include codes from system ResourceListColumnControlCS

CodeSystem: ActionIconCS
Id: action-icon
Title: "Action Icons"
Description: "Icons for action buttons of resource list pages and App Menu entries."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #plus "Plus" "Create something new."
* #patients "Patients" "Menu: patients."
* #encounters "Encounters" "Menu: encounters."
* #practitioners "Practitioners" "Menu: practitioners."
* #services "Services" "Menu: healthcare services."
* #invoices "Invoices" "Menu: invoices."
* #medications "Medications" "Menu: medications."
* #prescriptions "Prescriptions" "Menu: prescriptions."
* #scheduling "Scheduling" "Menu: scheduling."

ValueSet: ActionIconVS
Id: action-icon
Title: "Action Icons Value Set"
Description: "Icons for action buttons of resource list pages and App Menu entries."
* insert BedaLicense
* ^experimental = false
* include codes from system ActionIconCS

CodeSystem: ActionPlacementCS
Id: action-placement
Title: "Action Placements"
Description: "Where an action of a resource list page is shown."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #header "Header" "In the page header (or the card header). Launch context: the page context."
* #record "Record" "On each row. Launch context: the page context and the row (%resource)."
* #batch "Batch" "Above the table, for the selected rows. Launch context: the page context and a Bundle of the selected rows."

ValueSet: ActionPlacementVS
Id: action-placement
Title: "Action Placement Value Set"
Description: "Where an action of a resource list page is shown."
* insert BedaLicense
* ^experimental = false
* include codes from system ActionPlacementCS

CodeSystem: ComponentCS
Id: component
Title: "Components"
Description: """
Components every renderer provides. A project adds its own components in its own code system and registers them in its renderer;
the Component value set is extensible for that reason.
"""
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #export-csv "Export CSV" "Batch action: downloads the selected rows as CSV, one column per visible column of the page view, titles from the column descriptions."
* #placeholder "Placeholder" "A screen or widget that is not implemented yet: the renderer shows a placeholder with the title."

ValueSet: ComponentVS
Id: component
Title: "Component Value Set"
Description: "Components of a resource list or detail page renderer. Extensible: projects add codes of their own components."
* insert BedaLicense
* ^experimental = false
* include codes from system ComponentCS

CodeSystem: UserRoleCS
Id: user-role
Title: "User Role"
Description: "Default roles of Beda EMR users, used in useContext to choose the page for a role. A project with other roles uses its own code system in useContext; %role is the code either way."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #admin "Admin"
* #practitioner "Practitioner"
* #receptionist "Receptionist"
* #patient "Patient"

ValueSet: UserRoleVS
Id: user-role
Title: "User Role Value Set"
Description: "Roles of Beda EMR users."
* insert BedaLicense
* ^experimental = false
* include codes from system UserRoleCS

CodeSystem: PageContextCS
Id: page-context
Title: "Page Context"
Description: "List Context names for resources that a host page passes to an embedded resource list, in addition to the SDC launch context names."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #medicationKnowledge "Medication knowledge" "The MedicationKnowledge whose details page shows the list."
* #invoice "Invoice" "The Invoice whose details page shows the list."
* #filters "Filters" "The Parameters with the current filter values (%filters), for example to prefill a create form with the search text."
