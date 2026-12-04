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

Instance: patient-list
InstanceOf: ResourceListPage
Title: "Patient list"
Description: "PatientListDefault (src/containers/PatientList) for admin, receptionist and patient roles."
Usage: #example
* insert PageMeta(patient-list, PatientList, Patients)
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
  * input[0].type = #Patient
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/patient-edit"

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
