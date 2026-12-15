// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// Terminology used by the examples: a status value set for the status-tag column control,
// and the code system a project would use for the components it registers in its renderer.

CodeSystem: RecordStatusCS
Id: record-status
Title: "Record Status"
Description: "Whether a record is in use, for resources with a boolean active flag. Example terminology for the status-tag column control."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = true
* #active "Active" "The record is in use."
* #active ^extension[DisplayColor].valueString = "success"
* #inactive "Inactive" "The record is archived."
* #inactive ^extension[DisplayColor].valueString = "default"

ValueSet: RecordStatusVS
Id: record-status
Title: "Record Status Value Set"
Description: "Labels and colors of record statuses, as the status-tag column control shows them."
* insert BedaLicense
* ^experimental = true
* ^compose.include[0].system = "https://emr-core.beda.software/CodeSystem/record-status"
* ^compose.include[0].concept[0].code = #active
* ^compose.include[0].concept[0].display = "Active"
* ^compose.include[0].concept[0].designation[0].language = #de
* ^compose.include[0].concept[0].designation[0].value = "Aktiv"
* ^compose.include[0].concept[0].extension[0].url = "https://emr-core.beda.software/StructureDefinition/display-color"
* ^compose.include[0].concept[0].extension[0].valueString = "success"
* ^compose.include[0].concept[1].code = #inactive
* ^compose.include[0].concept[1].display = "Archived"
* ^compose.include[0].concept[1].designation[0].language = #de
* ^compose.include[0].concept[1].designation[0].value = "Archiviert"
* ^compose.include[0].concept[1].extension[0].url = "https://emr-core.beda.software/StructureDefinition/display-color"
* ^compose.include[0].concept[1].extension[0].valueString = "default"

CodeSystem: ExampleComponentCS
Id: example-component
Title: "Example Project Components"
Description: """
Components an example project registers in its renderer, next to the built-in ones of the Component code system.
A real project keeps such a code system in its own seeds.
"""
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = true
* #questionnaire-duplicate "Duplicate questionnaire" "Record action: copies the Questionnaire as a new draft and opens it in the builder."
* #patient-general-information "Patient general information" "Detail page widget: demographics and contacts of the patient."
* #patient-documents "Patient documents" "Detail page tab: documents of the patient with upload, preview and download."
* #encounter-details "Encounter details" "Detail page route: one encounter of the patient."
* #encounter-view-audit "Encounter view audit" "Detail page hook: records who opened the encounter; renders nothing."
* #encounter-summary "Encounter summary" "Detail page widget: type, period, practitioner and reason of the encounter."
* #encounter-documents "Encounter documents" "Detail page widget: documents of the encounter, from the documents section variable."
* #encounter-results "Encounter results" "Detail page tab: results of the encounter as a chart."
* #organization-scheduling "Organization scheduling" "App Menu screen: the scheduling calendar of the organization."

CodeSystem: ExampleRoleCS
Id: example-role
Title: "Example Project Roles"
Description: "Roles of an example project that has roles other than the default User Role codes. A real project keeps such a code system in its own seeds."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = true
* #practice-manager "Practice manager" "Manages locations, rooms and opening hours."
