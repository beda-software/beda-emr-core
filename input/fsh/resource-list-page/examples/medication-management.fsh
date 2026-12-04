// src/containers/MedicationManagement and the overview tab of src/containers/MedicationManagementDetail

Instance: medication-management-filters
InstanceOf: ResourceListFilters
Title: "Medication list filters"
Description: "Filter of the medication list: code."
Usage: #example
* insert FiltersMeta(medication-management-filters, MedicationManagementFilters, Medication list filters)
* item[0]
  * linkId = "code"
  * text = "Code"
  * type = #string
  * extension[entryFormat].valueString = "Search by code"

Instance: medication-management-view
InstanceOf: ResourceListView
Title: "Medication list columns"
Description: "Columns of the medication list."
Usage: #example
* insert ViewMeta(medication-management, MedicationManagement, Medication list, MedicationKnowledge)
* insert Column(name, Name, [[code.coding.first().display]])
* insert Tag(filter, code)
* insert Column(cost, Cost, [[cost.first().cost]])

Instance: medication-management
InstanceOf: ResourceListPage
Title: "Medication list"
Description: "MedicationManagement (src/containers/MedicationManagement). The MedicationKnowledge row is the launch context of the Batch questionnaire."
Usage: #example
* insert PageMeta(medication-management, MedicationManagement, Medications)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(medication-management-filters)
* insert ViewArtifact(medication-management)
* action[0]
  * title = "Medications"
  * input[0]
    * type = #MedicationKnowledge
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "MedicationKnowledge?code={{%filters.parameter.where(name='code').value}}"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Add Medication"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/medication-knowledge-create"
* action[0].action[+]
  * title = "Open"
  * input[0].type = #MedicationKnowledge
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/medications/' + %resource.id"
* action[0].action[+]
  * title = "Batch"
  * input[0].type = #MedicationKnowledge
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/medication-batch-create"

Instance: medication-batches-context
InstanceOf: ResourceListFilters
Title: "Medication batches context"
Description: "The medication batches list has no filters; it needs the MedicationKnowledge of the details page."
Usage: #example
* insert FiltersMeta(medication-batches-context, MedicationBatchesContext, Medication batches context)
* insert LaunchContext(PageContextCS#medicationKnowledge, MedicationKnowledge, The medication whose batches are listed)

Instance: medication-batches-view
InstanceOf: ResourceListView
Title: "Medication batch columns"
Description: "Columns of the medication batches list."
Usage: #example
* insert ViewMeta(medication-batches, MedicationBatches, Medication batches, Medication)
* insert Column(lotNumber, Lot number, [[batch.lotNumber]])
* insert Column(expirationDate, Expiration date, [[batch.expirationDate]])

Instance: medication-batches-report
InstanceOf: ResourceListView
Title: "Medication batches report"
Description: "Summary above the medication batches list: details of the medication and the number of available batches."
Usage: #example
* insert ViewMeta(medication-batches-report, MedicationBatchesReport, Medication batches report, Bundle)
* insert Column(ingredients, Ingredients, [[%medicationKnowledge.ingredient.where(isActive = true).select((item.ofType(CodeableConcept).coding.first().display | item.ofType(CodeableConcept).text).first() & ' | ' & strength.numerator.value.toString() & ' ' & strength.numerator.unit & ' / ' & strength.denominator.value.toString() & ' ' & strength.denominator.unit)]])
* select[0].column[=].collection = true
* insert Column(packaging, Packaging, [[%medicationKnowledge.packaging.type.coding.first().display]])
* insert Column(amount, Amount, [[%medicationKnowledge.amount]])
* insert Column(doseForm, Dose form, [[%medicationKnowledge.doseForm]])
* insert Column(cost, Cost, [[%medicationKnowledge.cost.first().cost]])
* insert Column(available, Available, total)

Instance: medication-batches
InstanceOf: ResourceListPage
Title: "Medication batches"
Description: "Overview tab of MedicationManagementDetail (src/containers/MedicationManagementDetail): active batches (Medication) of a MedicationKnowledge. The page context MedicationKnowledge is passed to every questionnaire, so the target questionnaire gets it under its own launch context name (CurrentMedicationKnowledge)."
Usage: #example
* insert PageMeta(medication-batches, MedicationBatches, Medication batches)
* type = ResourceListPageTypeCS#content
* insert FiltersArtifact(medication-batches-context)
* insert ViewArtifact(medication-batches)
* insert ReportArtifact(medication-batches-report)
* action[0]
  * title = "Batches"
  * input[0]
    * type = #Medication
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Medication?code={{%medicationKnowledge.code.coding.first().code}}&status=active"
* action[0].action[0]
  * title = "Add batch"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/medication-batch-create"
