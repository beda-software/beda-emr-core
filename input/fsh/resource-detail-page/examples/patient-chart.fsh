// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// Patient chart: a header with title, next appointment, status and actions; an archived banner;
// an Overview tab with a general information widget and an active conditions card; an Encounters tab with
// the patient encounters list and a nested encounter route; a Documents tab hidden from patients.

// ── Header buttons: a Resource List Page of type actions ─────────────────────

Instance: patient-chart-actions
InstanceOf: ResourceListPage
Title: "Patient chart actions"
Description: "Buttons of the patient chart header. Archive and Unarchive are shown depending on the patient."
Usage: #example
* insert PageMeta(patient-chart-actions, PatientChartActions, Patient actions)
* type = ResourceListPageTypeCS#actions
* action[0]
  * title = "Patient actions"
  * input[0].type = #Patient
* action[0].action[0]
  * title = "Edit demographics"
  * extension[modalWidth].valueString = "760px"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-edit"
* action[0].action[+]
  * title = "Archive"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-archive"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%patient.active != false"
* action[0].action[+]
  * title = "Unarchive"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-unarchive"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%patient.active = false"

// ── Overview card: a Resource List Page of type card ─────────────────────────

Instance: patient-conditions-context
InstanceOf: ResourceListFilters
Title: "Patient conditions context"
Description: "The conditions card has no filters; it needs the patient of the chart."
Usage: #example
* insert FiltersMeta(patient-conditions-context, PatientConditionsContext, Patient conditions context)
* insert LaunchContext($sdc-launchContext#patient, Patient, The patient whose conditions are listed)

Instance: patient-conditions-view
InstanceOf: ResourceListView
Title: "Patient conditions columns"
Description: "Columns of the active conditions card."
Usage: #example
* insert ViewMeta(patient-conditions, PatientConditions, Patient conditions, Condition)
* insert Column(condition, Condition, [[(code.text | code.coding.display).first()]])
* insert Column(onset, Onset, [[onset.ofType(dateTime)]])
* insert Tag(width, 120px)

Instance: patient-conditions
InstanceOf: ResourceListPage
Title: "Patient conditions"
Description: "Active conditions card of the patient chart overview, with Add in the card header and Edit on each row."
Usage: #example
* insert PageMeta(patient-conditions, PatientConditions, Active conditions)
* type = ResourceListPageTypeCS#card
* insert FiltersArtifact(patient-conditions-context)
* insert ViewArtifact(patient-conditions)
* action[0]
  * title = "Active conditions"
  * input[0]
    * type = #Condition
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Condition?patient={{%patient.id}}&clinical-status=active"
    * sort[0].path = "onset-date"
    * sort[0].direction = #descending
    * limit = 5
* action[0].action[0]
  * title = "Add"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/condition-create"
* action[0].action[+]
  * title = "Edit"
  * input[0].type = #Condition
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/condition-edit"

// ── The page ─────────────────────────────────────────────────────────────────

Instance: patient-chart
InstanceOf: ResourceDetailPage
Title: "Patient chart"
Description: "The patient chart as a Resource Detail Page."
Usage: #example
* identifier.value = "patient-chart"
* status = #final
* date = "2026-12-05"
* author[0].display = "Beda EMR"
* title = "Patient chart"
* extension[subject].extension[name].valueCoding = $sdc-launchContext#patient
* extension[subject].extension[type].valueCode = #Patient
* extension[variable][0].valueExpression
  * name = "nextAppointment"
  * language = #application/x-fhir-query
  * expression = "Appointment?patient={{%patient.id}}&date=ge{{today()}}&status=booked&_sort=date&_count=1"

// Header: title, title-right (next appointment, status, actions), archived banner
* section[0].title = "Header"
* insert PageSection(section[0], header, Shown above the tabs on every tab.)
* insert PageSection(section[0].section[0], title, Preferred name of the patient.)
* insert SectionValue(section[0].section[0], [[%patient.name.where(use = 'usual' or use = 'official').first().select(given.first() + ' ' + family)]])
* insert PageSection(section[0].section[1], title-right, Next appointment and status and actions.)
* insert PageSection(section[0].section[1].section[0], text, Start of the next booked appointment.)
* insert SectionValue(section[0].section[1].section[0], [['Next appointment: ' + %nextAppointment.entry.resource.start.first().toString()]])
* insert SectionCondition(section[0].section[1].section[0], [[%nextAppointment.entry.exists()]])
* insert PageSection(section[0].section[1].section[1], status, Active or archived.)
* insert SectionValue(section[0].section[1].section[1], [[iif(%patient.active = false, 'inactive', 'active')]])
* insert SectionArtifact(section[0].section[1].section[1], https://emr-core.beda.software/ValueSet/record-status)
* insert PageSection(section[0].section[1].section[2], actions, Edit and archive and unarchive.)
* insert SectionArtifact(section[0].section[1].section[2], https://emr-core.beda.software/PlanDefinition/patient-chart-actions)
* section[0].section[2].title = "Archived"
* insert PageSection(section[0].section[2], banner, This patient is archived. Unarchive the patient to book appointments.)
* insert SectionCondition(section[0].section[2], [[%patient.active = false]])

// Overview tab: general information on the left, active conditions on the right
* section[1].title = "Overview"
* insert TitleTranslation(section[1].title, de, Übersicht)
* insert PageSection(section[1], tab, Everything a clinician needs to see together.)
* insert SectionPath(section[1], overview)
* insert PageSection(section[1].section[0], area-left, Left column.)
* insert PageSection(section[1].section[0].section[0], component, Demographics and contacts.)
* insert SectionComponent(section[1].section[0].section[0], patient-general-information)
* insert PageSection(section[1].section[1], area-right, Right column.)
* section[1].section[1].section[0].title = "Active conditions"
* insert PageSection(section[1].section[1].section[0], card, Active conditions of the patient.)
* insert SectionArtifact(section[1].section[1].section[0], https://emr-core.beda.software/PlanDefinition/patient-conditions)

// Encounters tab: the embedded encounters list, and one encounter as a nested route
* section[2].title = "Encounters"
* insert TitleTranslation(section[2].title, de, Begegnungen)
* insert PageSection(section[2], tab, Encounters of the patient.)
* insert SectionPath(section[2], encounters)
* insert SectionArtifact(section[2], https://emr-core.beda.software/PlanDefinition/patient-encounters)
* insert PageSection(section[2].section[0], route, One encounter of the patient.)
* insert SectionPath(section[2].section[0], :encounterId)
* insert SectionComponent(section[2].section[0], encounter-details)

// Documents tab: a component, not for patients
* section[3].title = "Documents"
* insert TitleTranslation(section[3].title, de, Dokumente)
* insert PageSection(section[3], tab, Documents of the patient.)
* insert SectionPath(section[3], documents)
* insert SectionComponent(section[3], patient-documents)
* insert SectionCondition(section[3], [[%role != 'patient']])
