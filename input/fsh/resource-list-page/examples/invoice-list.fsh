// src/containers/InvoiceList

Instance: invoice-list-filters
InstanceOf: ResourceListFilters
Title: "Invoice list filters"
Description: "Filters of the invoice list: status, patient and practitioner."
Usage: #example
* insert FiltersMeta(invoice-list-filters, InvoiceListFilters, Invoice list filters)
* item[0]
  * linkId = "status"
  * text = "Status"
  * type = #string
  * extension[entryFormat].valueString = "Search by status"
* item[+]
  * linkId = "subject"
  * text = "Patient"
  * type = #reference
  * extension[entryFormat].valueString = "Search by patient"
  * extension[referenceResource].valueCode = #Patient
  * extension[choiceColumn].extension[path].valueString = "name.given.first() + ' ' + name.family"
  * extension[choiceColumn].extension[forDisplay].valueBoolean = true
* item[+]
  * linkId = "participant"
  * text = "Practitioner"
  * type = #reference
  * extension[entryFormat].valueString = "Search by practitioner"
  * extension[referenceResource].valueCode = #PractitionerRole
  * extension[choiceColumn].extension[path].valueString = "practitioner.display"
  * extension[choiceColumn].extension[forDisplay].valueBoolean = true

Instance: invoice-list-view
InstanceOf: ResourceListView
Title: "Invoice list columns"
Description: "Columns of the invoice list."
Usage: #example
* insert ViewMeta(invoice-list, InvoiceList, Invoice list, Invoice)
* insert Column(practitioner, Practitioner, [[participant.first().actor.resolve().practitioner.resolve().name.first()]])
* insert Tag(width, 15%)
* insert Column(patient, Patient, [[subject.resolve().name.first()]])
* insert Tag(width, 15%)
* insert Column(date, Date, date)
* insert Tag(width, 15%)
* insert Tag(sort, date)
* insert Column(status, Status, status)
* insert Tag(width, 10%)
* insert Tag(itemControl, invoice-status)
* insert Tag(sort, status)
* insert Column(amount, Amount, [[lineItem.priceComponent.amount.value.sum()]])
* insert Tag(width, 10%)
* insert Tag(itemControl, money)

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
