CodeSystem: ResourceListPageTypeCS
Id: resource-list-page-type
Title: "Resource List Page Type"
Description: "How a resource list page is shown in Beda EMR."
* ^caseSensitive = true
* ^experimental = false
* #page "Page" "A standalone page with a header: title, header actions and search bar (ResourceListPage)."
* #content "Content" "A list embedded into another page, for example a tab of the patient chart (ResourceListPageContent)."

ValueSet: ResourceListPageTypeVS
Id: resource-list-page-type
Title: "Resource List Page Type Value Set"
Description: "How a resource list page is shown in Beda EMR."
* ^experimental = false
* include codes from system ResourceListPageTypeCS

CodeSystem: ResourceListColumnTagCS
Id: resource-list-column-tag
Title: "Resource List Column Tag"
Description: "Names of ViewDefinition column tags that a resource list page renderer understands."
* ^caseSensitive = true
* ^experimental = false
* #itemControl "Item control" "Widget that renders the column value; the tag value is a code from the Resource List Column Control code system. Without it, the value is rendered by its FHIR type (HumanName, Period, date, dateTime, CodeableConcept, Reference and so on)."
* #width "Width" "Column width as a CSS length, for example 220px or 15%."
* #sort "Sort" "The column is sortable; the tag value is the search parameter used in _sort."
* #filter "Filter" "The filter with this linkId in the page's filter Questionnaire is also shown in the column header."

ValueSet: ResourceListColumnTagVS
Id: resource-list-column-tag
Title: "Resource List Column Tag Value Set"
Description: "Names of ViewDefinition column tags that a resource list page renderer understands."
* ^experimental = false
* include codes from system ResourceListColumnTagCS

CodeSystem: ResourceListColumnControlCS
Id: resource-list-column-control
Title: "Resource List Column Control"
Description: "Widgets for ViewDefinition columns whose value can not be rendered by its FHIR type alone."
* ^caseSensitive = true
* ^experimental = false
* #encounter-status-badge "Encounter status badge" "Colored badge for Encounter.status."
* #invoice-status "Invoice status" "Humanized Invoice.status."
* #active-status "Active status" "Active or Inactive, for a boolean active flag."
* #money "Money" "A decimal amount formatted as money."

ValueSet: ResourceListColumnControlVS
Id: resource-list-column-control
Title: "Resource List Column Control Value Set"
Description: "Widgets for ViewDefinition columns whose value can not be rendered by its FHIR type alone."
* ^experimental = false
* include codes from system ResourceListColumnControlCS

CodeSystem: ActionIconCS
Id: action-icon
Title: "Action Icons"
Description: "Icons for action buttons of resource list pages."
* ^caseSensitive = true
* ^experimental = false
* #plus "Plus" "Create something new."

ValueSet: ActionIconVS
Id: action-icon
Title: "Action Icons Value Set"
Description: "Icons for action buttons of resource list pages."
* ^experimental = false
* include codes from system ActionIconCS

CodeSystem: UserRoleCS
Id: user-role
Title: "User Role"
Description: "Roles of Beda EMR users, used in useContext to choose the page for a role."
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
* ^experimental = false
* include codes from system UserRoleCS

CodeSystem: PageContextCS
Id: page-context
Title: "Page Context"
Description: "Launch context names for resources that a host page passes to an embedded resource list, in addition to the SDC launch context names."
* ^caseSensitive = true
* ^experimental = false
* #medicationKnowledge "Medication knowledge" "The MedicationKnowledge whose details page shows the list."
* #invoice "Invoice" "The Invoice whose details page shows the list."
