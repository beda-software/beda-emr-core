// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/Prescriptions

Instance: prescriptions-filters
InstanceOf: ResourceListFilters
Title: "Prescriptions filters"
Description: "Filters of the prescriptions list. Patients do not get the patient filter."
Usage: #example
* insert FiltersMeta(prescriptions-filters, PrescriptionsFilters, Prescriptions filters)
* item[0]
  * linkId = "patient"
  * text = "Patient"
  * type = #reference
  * extension[entryFormat].valueString = "Patient"
  * extension[referenceResource].valueCode = #Patient
  * extension[choiceColumn].extension[path].valueString = "name.given.first() + ' ' + name.family"
  * extension[choiceColumn].extension[forDisplay].valueBoolean = true
  * extension[enableWhenExpression].valueExpression
    * language = #text/fhirpath
    * expression = "%role != 'patient'"
* item[+]
  * linkId = "requester"
  * text = "Requester"
  * type = #string
  * extension[entryFormat].valueString = "Requester"
* item[+]
  * linkId = "status"
  * text = "Status"
  * type = #choice
  * extension[entryFormat].valueString = "Status"
  * answerValueSet = "http://hl7.org/fhir/ValueSet/medicationrequest-status"

Instance: prescriptions-view
InstanceOf: ResourceListView
Title: "Prescriptions columns"
Description: "Columns of the prescriptions list; patient, requester and medication are resolved from the included resources."
Usage: #example
* insert ViewMeta(prescriptions, Prescriptions, Prescriptions, MedicationRequest)
* insert Column(patient, Patient, [[subject.resolve().name.first()]])
* insert Column(requester, Requester, [[requester.resolve().select(iif(resourceType = 'Organization', name, name.first()))]])
* insert Column(medication, Medication, [[(medication.ofType(Reference).resolve().code.coding.first().display | medication.ofType(CodeableConcept).coding.first().display).first()]])
* insert Column(batchNumber, Batch Number, [[medication.ofType(Reference).resolve().batch.lotNumber]])
* insert Column(status, Status, status)
* insert Column(date, Date, [[meta.extension('ex:createdAt').value]])

Instance: prescriptions
InstanceOf: ResourceListPage
Title: "Prescriptions"
Description: "Prescriptions (src/containers/Prescriptions). Confirm and Cancel are shown for active prescriptions with a known medication, and get the Medication as extra launch context."
Usage: #example
* insert PageMeta(prescriptions, Prescriptions, Prescriptions)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(prescriptions-filters)
* insert ViewArtifact(prescriptions)
* action[0]
  * title = "Prescriptions"
  * input[0]
    * type = #MedicationRequest
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "MedicationRequest?patient={{%filters.parameter.where(name='patient').value.reference}}&requester={{%filters.parameter.where(name='requester').value}}&status={{%filters.parameter.where(name='status').value.code}}&_include=MedicationRequest:subject:Patient&_include=MedicationRequest:requester&_include=MedicationRequest:medication:Medication"
    * sort[0].path = "_createdAt"
    * sort[0].direction = #descending
    * sort[1].path = "_id"
    * sort[1].direction = #ascending
    * limit = 10
* action[0].action[0]
  * title = "Confirm"
  * input[0].type = #MedicationRequest
  * input[+].type = #Medication
  * input[=].extension[value].valueExpression
    * language = #text/fhirpath
    * expression = "%resource.medication.ofType(Reference).resolve()"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/medication-request-confirm"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%resource.status = 'active' and %resource.medication.ofType(Reference).resolve().exists()"
* action[0].action[+]
  * title = "Cancel"
  * input[0].type = #MedicationRequest
  * input[+].type = #Medication
  * input[=].extension[value].valueExpression
    * language = #text/fhirpath
    * expression = "%resource.medication.ofType(Reference).resolve()"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/medication-request-cancel"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%resource.status = 'active' and %resource.medication.ofType(Reference).resolve().exists()"
