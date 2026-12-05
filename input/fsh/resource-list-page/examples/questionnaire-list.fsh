// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// src/containers/QuestionnaireList and src/containers/FormList: two pages over Questionnaire that share one view

Instance: questionnaire-list-view
InstanceOf: ResourceListView
Title: "Questionnaire list columns"
Description: "Columns of the questionnaire list and the forms library: the title, or the id when there is no title."
Usage: #example
* insert ViewMeta(questionnaire-list, QuestionnaireList, Questionnaire list, Questionnaire)
* insert Column(name, Name, [[iif(title.exists(), title, id)]])

Instance: questionnaire-list-filters
InstanceOf: ResourceListFilters
Title: "Questionnaire list filters"
Description: "Filter of the questionnaire list: a name search split by spaces."
Usage: #example
* insert FiltersMeta(questionnaire-list-filters, QuestionnaireListFilters, Questionnaire list filters)
* item[0]
  * linkId = "questionnaire"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Find questionnaire"

RuleSet: QuestionnaireBuilderActions
* action[0].action[0]
  * title = "Add questionnaire"
  * extension[icon].valueCode = #plus
  * definitionUri = "/questionnaires/builder"
* action[0].action[+]
  * title = "Aidbox form builder"
  * extension[icon].valueCode = #plus
  * definitionUri = "/questionnaires/aidbox-builder"
* action[0].action[+]
  * title = "AI builder"
  * input[0].type = #Questionnaire
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/questionnaires/' + %resource.id + '/edit'"
* action[0].action[+]
  * title = "SDC IDE"
  * input[0].type = #Questionnaire
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "%sdcIdeUrl + '/' + %resource.id + '?client=sdc-ide'"
* action[0].action[+]
  * title = "Aidbox Forms Builder"
  * input[0].type = #Questionnaire
  * definitionUri.extension[route].valueExpression
    * language = #text/fhirpath
    * expression = "'/questionnaires/' + %resource.id + '/aidbox-forms-builder/edit'"
* action[0].action[+]
  * title = "Duplicate"
  * extension[placement].valueCode = #record
  * input[0].type = #Questionnaire
  * extension[component].valueCode = ExampleComponentCS#questionnaire-duplicate

Instance: questionnaire-list
InstanceOf: ResourceListPage
Title: "Questionnaire list"
Description: "QuestionnaireList (src/containers/QuestionnaireList). SDC IDE is an absolute URL built from the sdcIdeUrl configuration value, so it opens outside the EMR."
Usage: #example
* insert PageMeta(questionnaire-list, QuestionnaireList, Questionnaires)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(questionnaire-list-filters)
* insert ViewArtifact(questionnaire-list)
* action[0]
  * title = "Questionnaires"
  * input[0]
    * type = #Questionnaire
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Questionnaire?name:contains={{%filters.parameter.where(name='questionnaire').value.split(' ')}}"
* insert SortByLastUpdated
* insert QuestionnaireBuilderActions

Instance: form-list-filters
InstanceOf: ResourceListFilters
Title: "Forms library filters"
Description: "Filter of the forms library: a name search split by spaces."
Usage: #example
* insert FiltersMeta(form-list-filters, FormListFilters, Forms library filters)
* item[0]
  * linkId = "form"
  * text = "Name"
  * type = #string
  * extension[entryFormat].valueString = "Find form"

Instance: form-list
InstanceOf: ResourceListPage
Title: "Forms library"
Description: "FormList (src/containers/FormList): questionnaires of the form-library context. Uses the questionnaire list view."
Usage: #example
* insert PageMeta(form-list, FormList, Forms Library)
* type = ResourceListPageTypeCS#page
* insert FiltersArtifact(form-list-filters)
* insert ViewArtifact(questionnaire-list)
* action[0]
  * title = "Forms Library"
  * input[0]
    * type = #Questionnaire
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Questionnaire?context=form-library&name:contains={{%filters.parameter.where(name='form').value.split(' ')}}"
* insert SortByLastUpdated
* insert QuestionnaireBuilderActions
