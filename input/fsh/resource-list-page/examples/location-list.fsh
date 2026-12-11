// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// A tree: top-level locations with their rooms nested under them

Instance: location-list-filters
InstanceOf: ResourceListFilters
Title: "Location list filters"
Description: "Filter of the location list: name."
Usage: #example
* insert FiltersMeta(location-list-filters, LocationListFilters, Location list filters)
* item[0]
  * linkId = "name"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Search by name"

Instance: location-list-view
InstanceOf: ResourceListView
Title: "Location list columns"
Description: "Columns of the location list; the same columns are used for the nested rooms."
Usage: #example
* insert ViewMeta(location-list, LocationList, Location list, Location)
* insert Column(name, Name, name)
* insert Tag(sort, name)
* insert Column(status, Status, status)

Instance: location-list
InstanceOf: ResourceListPage
Title: "Location list"
Description: """
Locations with their rooms as nested rows (ResourceListPage extractPrimaryResources / extractChildrenResources).
The page is for a project role (practice-manager) from the project's own role code system.
The search returns top-level locations and, through _revinclude, their rooms; the rows extension takes the matched
locations as rows and the included rooms of each location as its children.
"""
Usage: #example
* insert PageMeta(location-list, LocationList, Locations)
* type = ResourceListPageTypeCS#page
* useContext[0].code = $usage-context-type#user
* useContext[0].valueCodeableConcept = ExampleRoleCS#practice-manager
* insert FiltersArtifact(location-list-filters)
* insert ViewArtifact(location-list)
* action[0]
  * title = "Locations"
  * input[0]
    * type = #Location
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Location?partof:missing=true&_revinclude=Location:partof&name:contains={{%filters.parameter.where(name='name').value}}"
    * extension[rows].extension[primary].valueExpression
      * language = #text/fhirpath
      * expression = "%bundle.entry.where(search.mode = 'match').resource"
    * extension[rows].extension[children].valueExpression
      * language = #text/fhirpath
      * expression = "%bundle.entry.resource.ofType(Location).where(partOf.reference = 'Location/' + %resource.id)"
    * sort[0].path = "name"
    * sort[0].direction = #ascending
    * limit = 20
* action[0].action[0]
  * title = "Add location"
  * extension[icon].valueCode = #plus
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/location-create"
* action[0].action[+]
  * title = "Add room"
  * input[0].type = #Location
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/location-room-create"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%resource.partOf.exists().not()"
