// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/HealthcareServiceList

Instance: healthcare-service-list-filters
InstanceOf: ResourceListFilters
Title: "Healthcare service list filters"
Description: "Filter of the healthcare service list: name."
Usage: #example
* insert FiltersMeta(healthcare-service-list-filters, HealthcareServiceListFilters, Healthcare service list filters)
* item[0]
  * linkId = "name"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Search by name"

Instance: healthcare-service-list-view
InstanceOf: ResourceListView
Title: "Healthcare service list columns"
Description: "Columns of the healthcare service list."
Usage: #example
* insert ViewMeta(healthcare-service-list, HealthcareServiceList, Healthcare service list, HealthcareService)
* insert Column(type, Type, name)
* insert Tag(width, 20%)
* insert Tag(sort, name)
* insert Column(duration, Duration (minutes\), [[extension('urn:extensions:healthcare-service-duration').value]])
* insert Tag(width, 20%)
* insert Column(active, Status, active)
* insert Tag(width, 20%)
* insert Tag(itemControl, active-status)
* insert Tag(sort, active)

Instance: healthcare-service-list
InstanceOf: ResourceListPage
Title: "Healthcare service list"
Description: "HealthcareServiceList (src/containers/HealthcareServiceList). Activate and Deactivate are one questionnaire shown under two titles, depending on the row."
Usage: #example
* insert PageMeta(healthcare-service-list, HealthcareServiceList, Healthcare Services)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(healthcare-service-list-filters)
* insert ViewArtifact(healthcare-service-list)
* action[0]
  * title = "Healthcare Services"
  * input[0]
    * type = #HealthcareService
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "HealthcareService?name={{%filters.parameter.where(name='name').value}}"
    * limit = 10
* insert SortByLastUpdated
* action[0].action[0]
  * title = "Add healthcare service"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/healthcare-service-create"
* action[0].action[+]
  * title = "Edit"
  * input[0].type = #HealthcareService
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/healthcare-service-edit"
* action[0].action[+]
  * title = "Deactivate"
  * input[0].type = #HealthcareService
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/healthcare-service-change-activity"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%resource.active = true"
* action[0].action[+]
  * title = "Activate"
  * input[0].type = #HealthcareService
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/healthcare-service-change-activity"
  * condition[0].kind = #applicability
  * condition[0].expression
    * language = #text/fhirpath
    * expression = "%resource.active != true"
