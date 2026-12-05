// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/EncounterList

Instance: encounter-list-filters
InstanceOf: ResourceListFilters
Title: "Encounter list filters"
Description: "Filters of the encounter list: patient, practitioner and a date range."
Usage: #example
* insert FiltersMeta(encounter-list-filters, EncounterListFilters, Encounter list filters)
* item[0]
  * linkId = "patient"
  * text = "Patient"
  * type = #reference
  * extension[entryFormat].valueString = "Search by patient"
  * extension[referenceResource].valueCode = #Patient
  * extension[choiceColumn].extension[path].valueString = "name.given.first() + ' ' + name.family"
  * extension[choiceColumn].extension[forDisplay].valueBoolean = true
* item[+]
  * linkId = "practitioner"
  * text = "Practitioner"
  * type = #string
  * extension[entryFormat].valueString = "Search by practitioner"
* item[+]
  * linkId = "date"
  * text = "Date"
  * type = #group
  * item[0]
    * linkId = "date-start"
    * text = "Start date"
    * type = #date
    * extension[entryFormat].valueString = "Start date"
  * item[+]
    * linkId = "date-end"
    * text = "End date"
    * type = #date
    * extension[entryFormat].valueString = "End date"

Instance: encounter-list-view
InstanceOf: ResourceListView
Title: "Encounter list columns"
Description: "Columns of the encounter list; patient and practitioner are resolved from the included resources."
Usage: #example
* insert ViewMeta(encounter-list, EncounterList, Encounter list, Encounter)
* insert Column(patient, Patient, [[subject.resolve().name.first()]])
* insert Column(practitioner, Practitioner, [[participant.first().individual.resolve().select(iif(resourceType = 'PractitionerRole', practitioner.resolve(), $this)).name.first()]])
* insert Column(status, Status, status)
* insert Tag(itemControl, encounter-status-badge)
* insert Column(date, Date, period)
* insert Tag(width, 220px)
* insert Tag(sort, date)

Instance: encounter-list
InstanceOf: ResourceListPage
Title: "Encounter list"
Description: "EncounterList (src/containers/EncounterList). A practitioner sees only their own encounters."
Usage: #example
* insert PageMeta(encounter-list, EncounterList, Encounters)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(encounter-list-filters)
* insert ViewArtifact(encounter-list)
* action[0]
  * title = "Encounters"
  * input[0]
    * type = #Encounter
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Encounter?patient={{%filters.parameter.where(name='patient').value.reference}}&participant-display={{%filters.parameter.where(name='practitioner').value}}&date=ge{{%filters.parameter.where(name='date-start').value}}&date=le{{%filters.parameter.where(name='date-end').value}}&participant={{iif(%role = 'practitioner', %practitioner.id)}}&_include:iterate=Encounter:subject&_include:iterate=Encounter:participant:PractitionerRole&_include:iterate=Encounter:participant:Practitioner&_include:iterate=PractitionerRole:practitioner:Practitioner"
    * sort[0].path = "date"
    * sort[0].direction = #descending
    * sort[1].path = "_id"
    * sort[1].direction = #ascending
    * limit = 10
* action[0].action[0]
  * title = "Open"
  * input[0].type = #Encounter
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/patients/' + %resource.subject.reference.split('/').last() + '/encounters/' + %resource.id"
* action[0].action[+]
  * title = "Video call"
  * input[0].type = #Encounter
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/encounters/' + %resource.id + '/video'"
