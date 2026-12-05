// These ResourceListPage examples are kept out of the build: IG Publisher 6.0.0-snapshot1 fails to convert
// a PlanDefinition whose DataRequirement.type is Invoice or MedicationKnowledge ("Unknown FHIRTypes code").
// Their filter Questionnaires and ViewDefinitions are built from input/fsh/resource-list-page/examples.
// Move them back into the matching example files once the publisher handles these types.

// from invoice-list.fsh
Instance: invoice-list
InstanceOf: ResourceListPage
Title: "Invoice list"
Description: "InvoiceList (src/containers/InvoiceList). Patients can open invoices but not cancel or pay them."
Usage: #example
* insert PageMeta(invoice-list, InvoiceList, Invoices)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(invoice-list-filters)
* insert ViewArtifact(invoice-list)
* action[0]
  * title = "Invoices"
  * input[0]
    * type = #Invoice
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Invoice?status={{%filters.parameter.where(name='status').value}}&subject={{%filters.parameter.where(name='subject').value.reference}}&participant={{%filters.parameter.where(name='participant').value.reference}}&_include:iterate=Invoice:patient:Patient&_include:iterate=Invoice:participant:PractitionerRole&_include:iterate=PractitionerRole:practitioner:Practitioner"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Open"
  * input[0].type = #Invoice
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "%resource.id"
* action[0].action[+]
  * title = "Cancel"
  * input[0].type = #Invoice
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/cancel-invoice"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%role != 'patient'"
* action[0].action[+]
  * title = "Pay"
  * input[0].type = #Invoice
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/pay-invoice"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%role != 'patient'"

// from invoice-details.fsh
Instance: invoice-details
InstanceOf: ResourceListPage
Title: "Invoice details"
Description: "InvoiceDetails (src/containers/InvoiceDetails): line items of an invoice with a summary report."
Usage: #example
* insert PageMeta(invoice-details, InvoiceDetails, Medical Services Invoice)
* type = ResourceListPageTypeCS#page
* insert ListContext(PageContextCS#invoice, Invoice, The invoice whose line items are listed)
* insert ViewArtifact(invoice-details)
* insert ReportArtifact(invoice-details-report)
* action[0]
  * title = "Line items"
  * input[0]
    * type = #Invoice
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Invoice?_id={{%invoice.id}}&_include:iterate=Invoice:subject:Patient&_include:iterate=Invoice:participant:PractitionerRole&_include:iterate=PractitionerRole:practitioner:Practitioner"

// from medication-management.fsh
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
