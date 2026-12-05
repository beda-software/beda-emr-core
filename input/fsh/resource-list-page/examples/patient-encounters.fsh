// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/components/PatientEncounter (encounters tab of the patient chart) and the encounter tab of src/containers/PatientDetails/new.tsx

Instance: patient-encounters-context
InstanceOf: ResourceListFilters
Title: "Patient encounters context"
Description: "The patient encounters list has no filters; it needs the patient of the chart."
Usage: #example
* insert FiltersMeta(patient-encounters-context, PatientEncountersContext, Patient encounters context)
* insert LaunchContext($sdc-launchContext#patient, Patient, The patient whose encounters are listed)

Instance: patient-encounters-view
InstanceOf: ResourceListView
Title: "Patient encounters columns"
Description: "Columns of the patient encounters list."
Usage: #example
* insert ViewMeta(patient-encounters, PatientEncounters, Patient encounters, Encounter)
* insert Column(practitioner, Practitioner, [[participant.first().individual.resolve().select(iif(resourceType = 'PractitionerRole', practitioner.resolve(), $this)).name.first()]])
* insert Column(status, Status, status)
* insert Tag(itemControl, encounter-status-badge)
* insert Column(date, Date, period)
* insert Tag(width, 250px)
* insert Tag(sort, date)

Instance: patient-encounters
InstanceOf: ResourceListPage
Title: "Patient encounters"
Description: "PatientEncounter (src/components/PatientEncounter): encounters tab of the patient chart. The create button has a different title for patients. The chart patient is passed to every questionnaire."
Usage: #example
* insert PageMeta(patient-encounters, PatientEncounters, Encounters)
* type = ResourceListPageTypeCS#content
* insert FiltersArtifact(patient-encounters-context)
* insert ViewArtifact(patient-encounters)
* action[0]
  * title = "Encounters"
  * input[0]
    * type = #Encounter
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Encounter?subject={{%patient.id}}&_include:iterate=Encounter:subject&_include:iterate=Encounter:participant:PractitionerRole&_include:iterate=Encounter:participant:Practitioner&_include:iterate=PractitionerRole:practitioner:Practitioner"
    * sort[0].path = "date"
    * sort[0].direction = #descending
    * sort[1].path = "_id"
    * sort[1].direction = #ascending
    * limit = 10
* action[0].action[0]
  * title = "Create Encounter"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/encounter-create"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%role != 'patient'"
* action[0].action[+]
  * title = "Request Appointment"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/encounter-create"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%role = 'patient'"
* action[0].action[+]
  * title = "Open"
  * input[0].type = #Encounter
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %patient.id + '/encounters/' + %resource.id"
* action[0].action[+]
  * title = "Video call"
  * input[0].type = #Encounter
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/encounters/' + %resource.id + '/video'"

Instance: patient-encounters-new-filters
InstanceOf: ResourceListFilters
Title: "Patient encounters filters (new patient details)"
Description: "Filters of the encounter tab of the new patient details page, and the patient of the page."
Usage: #example
* insert FiltersMeta(patient-encounters-new-filters, PatientEncountersNewFilters, Patient encounters filters)
* insert LaunchContext($sdc-launchContext#patient, Patient, The patient whose encounters are listed)
* item[0]
  * linkId = "name"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Find encounter"
* item[+]
  * linkId = "status"
  * text = "Status"
  * type = #choice
  * extension[entryFormat].valueString = "Choose status"
  * answerOption[0].valueCoding = http://hl7.org/fhir/encounter-status#in-progress "In progress"
  * answerOption[+].valueCoding = http://hl7.org/fhir/encounter-status#finished "Finished"

Instance: patient-encounters-new-view
InstanceOf: ResourceListView
Title: "Patient encounters columns (new patient details)"
Description: "Columns of the encounter tab of the new patient details page."
Usage: #example
* insert ViewMeta(patient-encounters-new, PatientEncountersNew, Patient encounters, Encounter)
* insert Column(practitioner, Practitioner, [[participant.first().individual.display]])
* insert Column(status, Status, status)
* insert Tag(filter, status)
* insert Column(date, Date, period)
* insert Tag(width, 250px)

Instance: patient-encounters-new-report
InstanceOf: ResourceListView
Title: "Patient encounters report (new patient details)"
Description: "Summary above the encounter tab of the new patient details page."
Usage: #example
* insert ViewMeta(patient-encounters-new-report, PatientEncountersNewReport, Patient encounters report, Bundle)
* insert Column(total, Number of Encounters, total)

Instance: patient-encounters-new
InstanceOf: ResourceListPage
Title: "Patient encounters (new patient details)"
Description: "Encounter tab of NewPatientDetails (src/containers/PatientDetails/new.tsx), with a batch action and a report. The source passes an empty questionnaire id to Finish encounters; finish-encounters stands for it here."
Usage: #example
* insert PageMeta(patient-encounters-new, PatientEncountersNew, Encounters)
* type = ResourceListPageTypeCS#content
* insert FiltersArtifact(patient-encounters-new-filters)
* insert ViewArtifact(patient-encounters-new)
* insert ReportArtifact(patient-encounters-new-report)
* action[0]
  * title = "Encounters"
  * input[0]
    * type = #Encounter
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Encounter?patient={{%patient.id}}&_ilike={{%filters.parameter.where(name='name').value}}&status={{%filters.parameter.where(name='status').value.code}}"
* action[0].action[0]
  * title = "Create encounter"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/encounter-create"
* action[0].action[+]
  * title = "Open"
  * input[0].type = #Encounter
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients2/' + %resource.id + '/encounter'"
* action[0].action[+]
  * title = "Finish encounters"
  * input[0].type = #Bundle
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/finish-encounters"
