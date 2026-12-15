// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/PractitionerList

Instance: practitioner-list-filters
InstanceOf: ResourceListFilters
Title: "Practitioner list filters"
Description: "Filter of the practitioner list: name."
Usage: #example
* insert FiltersMeta(practitioner-list-filters, PractitionerListFilters, Practitioner list filters)
* item[0]
  * linkId = "name"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Search by name"

Instance: practitioner-list-view
InstanceOf: ResourceListView
Title: "Practitioner list columns"
Description: "Columns of the practitioner list; specialties come from the reverse-included PractitionerRoles."
Usage: #example
* insert ViewMeta(practitioner-list, PractitionerList, Practitioner list, Practitioner)
* insert Column(name, Name, [[name.first()]])
* insert Tag(width, 20%)
* insert Tag(filter, name)
* insert Column(specialty, Specialty, [[%bundle.entry.resource.ofType(PractitionerRole).where(practitioner.reference = 'Practitioner/' + %resource.id).specialty.first().coding.first().display]])
* select[0].column[=].collection = true
* insert Tag(width, 30%)

Instance: practitioner-list
InstanceOf: ResourceListPage
Title: "Practitioner list"
Description: "PractitionerList (src/containers/PractitionerList)."
Usage: #example
* insert PageMeta(practitioner-list, PractitionerList, Practitioners)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(practitioner-list-filters)
* insert ViewArtifact(practitioner-list)
* action[0]
  * title = "Practitioners"
  * input[0]
    * type = #Practitioner
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Practitioner?name={{%filters.parameter.where(name='name').value}}&_revinclude=PractitionerRole:practitioner"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Add new practitioner"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/practitioner-create"
* action[0].action[+]
  * title = "Open"
  * input[0].type = #Practitioner
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/practitioners/' + %resource.id"
