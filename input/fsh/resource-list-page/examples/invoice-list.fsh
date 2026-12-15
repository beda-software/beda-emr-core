// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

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
