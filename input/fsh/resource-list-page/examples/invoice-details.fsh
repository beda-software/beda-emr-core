// src/containers/InvoiceDetails: the rows are the line items of one Invoice, not resources

Instance: invoice-details-context
InstanceOf: ResourceListFilters
Title: "Invoice details context"
Description: "The invoice details page has no filters; it needs the Invoice from the route."
Usage: #example
* insert FiltersMeta(invoice-details-context, InvoiceDetailsContext, Invoice details context)
* insert LaunchContext(PageContextCS#invoice, Invoice, The invoice whose line items are listed)

Instance: invoice-details-view
InstanceOf: ResourceListView
Title: "Invoice line item columns"
Description: "Columns of the invoice details page: forEach makes one row per Invoice.lineItem."
Usage: #example
* insert ViewMeta(invoice-details, InvoiceDetails, Invoice line items, Invoice)
* select[0].forEach = "lineItem"
* insert Column(name, Name, [[(chargeItem.ofType(CodeableConcept).coding.display | chargeItem.ofType(Reference).display).first()]])
* insert Column(quantity, Quantity, 1)
* insert Tag(width, 10%)
* insert Column(rate, Rate, [[priceComponent.where(type = 'base').amount.value.sum()]])
* insert Tag(width, 15%)
* insert Tag(itemControl, money)
* insert Column(tax, Tax, [[priceComponent.where(type = 'tax').amount.value.sum()]])
* insert Tag(width, 15%)
* insert Tag(itemControl, money)
* insert Column(amount, Amount, [[priceComponent.amount.value.sum()]])
* insert Tag(width, 15%)
* insert Tag(itemControl, money)

Instance: invoice-details-report
InstanceOf: ResourceListView
Title: "Invoice details report"
Description: "Summary above the invoice line items: patient, practitioner, date, status and total."
Usage: #example
* insert ViewMeta(invoice-details-report, InvoiceDetailsReport, Invoice details report, Bundle)
* insert Column(patient, Patient, [[entry.resource.ofType(Patient).first().name.first()]])
* insert Column(practitioner, Practitioner, [[entry.resource.ofType(Practitioner).first().name.first()]])
* insert Column(date, Date, [[entry.resource.ofType(Invoice).first().date]])
* insert Column(status, Status, [[entry.resource.ofType(Invoice).first().status]])
* insert Tag(itemControl, invoice-status)
* insert Column(total, Total, [[entry.resource.ofType(Invoice).first().lineItem.priceComponent.amount.value.sum()]])
* insert Tag(itemControl, money)

Instance: invoice-details
InstanceOf: ResourceListPage
Title: "Invoice details"
Description: "InvoiceDetails (src/containers/InvoiceDetails): line items of an invoice with a summary report."
Usage: #example
* insert PageMeta(invoice-details, InvoiceDetails, Medical Services Invoice)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(invoice-details-context)
* insert ViewArtifact(invoice-details)
* insert ReportArtifact(invoice-details-report)
* action[0]
  * title = "Line items"
  * input[0]
    * type = #Invoice
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Invoice?_id={{%invoice.id}}&_include:iterate=Invoice:subject:Patient&_include:iterate=Invoice:participant:PractitionerRole&_include:iterate=PractitionerRole:practitioner:Practitioner"
