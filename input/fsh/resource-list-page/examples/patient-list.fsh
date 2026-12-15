// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/PatientList: PatientListDefault (admin, receptionist, patient) and PatientListConsent (practitioner)

Instance: patient-list-filters
InstanceOf: ResourceListFilters
Title: "Patient list filters"
Description: "Filters of both PatientList pages: a name search split by spaces and the passed assessment."
Usage: #example
* insert FiltersMeta(patient-list-filters, PatientListFilters, Patient list filters)
* item[0]
  * linkId = "name"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Find patient"
* insert TitleTranslation(item[0].text, de, Name)
* insert TitleTranslation(item[0].extension[entryFormat].valueString, de, Patient suchen)
* item[+]
  * linkId = "assessment"
  * text = "Passed assessment"
  * type = #choice
  * answerOption[0].valueCoding = #heavy-menstrual-bleeding-screening "HMB assessment"

Instance: patient-list-view
InstanceOf: ResourceListView
Title: "Patient list columns"
Description: "Columns of PatientListDefault: one row per Patient."
Usage: #example
* insert ViewMeta(patient-list, PatientList, Patient list, Patient)
* insert Column(name, Name, [[name.first()]])
* insert Tag(width, 300px)
* insert Tag(filter, name)
* insert Column(birthDate, Birth date, birthDate)
* insert Tag(width, 150px)
* insert Column(ssn, SSN, [[identifier.where(system = 'http://hl7.org/fhir/sid/us-ssn').value.first()]])
* insert Tag(width, 250px)
* insert Column(status, Status, [[iif(active = false, 'inactive', 'active')]])
* insert Tag(itemControl, status-tag)
* insert Tag(valueSet, https://emr-core.beda.software/ValueSet/record-status)
* insert Tag(title:de, Status)
* insert Column(phone, Phone, [[telecom.where(system = 'phone').value.first()]])
* insert Tag(hidden, true)
* insert Tag(title:de, Telefon)

Instance: patient-list
InstanceOf: ResourceListPage
Title: "Patient list"
Description: """
PatientListDefault (src/containers/PatientList) for admin, receptionist and patient roles.
Also shows the newer features: a header action that passes the filters to the create form and opens the created
patient (explicit placement, launch context name, on success route), a wide edit modal, a CSV export of the selected
rows and a German title.
"""
Usage: #example
* insert PageMeta(patient-list, PatientList, Patients)
* insert TitleTranslation(title, de, Patienten)
* type = ResourceListPageTypeCS#page
* insert ForRole(admin)
* insert ForRole(receptionist)
* insert ForRole(patient)
* insert FiltersArtifact(patient-list-filters)
* insert ViewArtifact(patient-list)
* action[0]
  * title = "Patients"
  * input[0]
    * type = #Patient
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Patient?name:contains={{%filters.parameter.where(name='name').value.split(' ')}}&_has:QuestionnaireResponse:subject:questionnaire={{%filters.parameter.where(name='assessment').value.code}}"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Add patient"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-create"
* insert TitleTranslation(action[0].action[0].title, de, Patient hinzufügen)
* action[0].action[+]
  * title = "Create from search"
  * extension[placement].valueCode = #header
  * extension[onSuccessRoute].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %extracted.entry.response.location.where(startsWith('Patient/')).first().split('/')[1]"
  * input[0].type = #Parameters
  * input[0].extension[value].valueExpression
    * language = #text/fhirpath
    * expression = "%filters"
  * input[0].extension[name].valueCoding = PageContextCS#filters
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-create"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%filters.parameter.where(name = 'name').value.exists()"
* action[0].action[+]
  * title = "Chart"
  * input[0].type = #Patient
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %resource.id"
* action[0].action[+]
  * title = "AI Chart"
  * input[0].type = #Patient
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/ai-chart/' + %resource.id"
* action[0].action[+]
  * title = "Forms"
  * input[0].type = #Patient
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %resource.id + '/forms'"
* action[0].action[+]
  * title = "Edit"
  * extension[modalWidth].valueString = "760px"
  * input[0].type = #Patient
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-edit"
* action[0].action[+]
  * title = "Export CSV"
  * extension[placement].valueCode = #batch
  * extension[component].valueCode = ComponentCS#export-csv
  * input[0].type = #Bundle

Instance: patient-list-consent-view
InstanceOf: ResourceListView
Title: "Patient list columns (Consent)"
Description: "Columns of PatientListConsent: one row per data-sharing Consent, showing its included Patient."
Usage: #example
* insert ViewMeta(patient-list-consent, PatientListConsent, Patient list by consent, Consent)
* insert Column(name, Name, [[patient.resolve().name.first()]])
* insert Tag(width, 300px)
* insert Tag(filter, name)
* insert Column(birthDate, Birth date, [[patient.resolve().birthDate]])
* insert Tag(width, 150px)
* insert Column(ssn, SSN, [[patient.resolve().identifier.where(system = 'http://hl7.org/fhir/sid/us-ssn').value.first()]])
* insert Tag(width, 250px)

Instance: patient-list-practitioner
InstanceOf: ResourceListPage
Title: "Patient list (practitioner)"
Description: "PatientListConsent (src/containers/PatientList) for the practitioner role: patients who shared their data with the practitioner. Uses the same filters as the default patient list."
Usage: #example
* insert PageMeta(patient-list-practitioner, PatientListPractitioner, Patients)
* type = ResourceListPageTypeCS#page
* insert ForRole(practitioner)
* insert FiltersArtifact(patient-list-filters)
* insert ViewArtifact(patient-list-consent)
* action[0]
  * title = "Patients"
  * input[0]
    * type = #Consent
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Consent?status=active&category=data-sharing&period={{today()}}&actor={{%practitioner.id}}&_include=Consent:patient:Patient&patient:Patient.name:contains={{%filters.parameter.where(name='name').value.split(' ')}}&patient:Patient._has:QuestionnaireResponse:subject:questionnaire={{%filters.parameter.where(name='assessment').value.code}}"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Add patient"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-create"
* action[0].action[+]
  * title = "Chart"
  * input[0].type = #Consent
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %resource.patient.reference.split('/').last()"
* action[0].action[+]
  * title = "AI Chart"
  * input[0].type = #Consent
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/ai-chart/' + %resource.patient.reference.split('/').last()"
* action[0].action[+]
  * title = "Forms"
  * input[0].type = #Consent
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %resource.patient.reference.split('/').last() + '/forms'"
* action[0].action[+]
  * title = "Edit"
  * input[0].type = #Consent
  * input[+].type = #Patient
  * input[=].extension[value].valueExpression
    * language = #text/fhirpath
    * expression = "%resource.patient.resolve()"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-edit"
