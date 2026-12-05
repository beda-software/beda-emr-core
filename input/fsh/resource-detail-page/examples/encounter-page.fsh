// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

// Encounter page: shows what the patient chart does not.
// * a FHIRPath page variable built on an x-fhir-query variable (the encounter's patient), passed by name to the
//   patient conditions card, whose filter Questionnaire declares a patient launch context;
// * a section variable (documents of the encounter) used by a component below it;
// * a hook component that renders nothing (view audit);
// * a banner with actions; top and bottom areas; a list in an area; a nested route that shows a list.

// ── Banner buttons ───────────────────────────────────────────────────────────

Instance: encounter-actions
InstanceOf: ResourceListPage
Title: "Encounter actions"
Description: "Buttons of the in-progress banner of the encounter page."
Usage: #example
* insert PageMeta(encounter-actions, EncounterActions, Encounter actions)
* type = ResourceListPageTypeCS#actions
* action[0]
  * title = "Encounter actions"
  * input[0].type = #Encounter
* action[0].action[0]
  * title = "Finish encounter"
  * definitionCanonical = "https://aidbox.emr.beda.software/fhir/Questionnaire/encounter-finish"

// ── Observations list, used in an area and in a route ────────────────────────

Instance: encounter-observations-context
InstanceOf: ResourceListFilters
Title: "Encounter observations context"
Description: "The observations list has no filters; it needs the encounter of the page."
Usage: #example
* insert FiltersMeta(encounter-observations-context, EncounterObservationsContext, Encounter observations context)
* insert LaunchContext($sdc-launchContext#encounter, Encounter, The encounter whose observations are listed)

Instance: encounter-observations-view
InstanceOf: ResourceListView
Title: "Encounter observations columns"
Description: "Columns of the observations of an encounter."
Usage: #example
* insert ViewMeta(encounter-observations, EncounterObservations, Encounter observations, Observation)
* insert Column(observation, Observation, [[(code.text | code.coding.display).first()]])
* insert Column(value, Value, [[value.ofType(Quantity)]])
* insert Column(effective, Date, [[effective.ofType(dateTime)]])
* insert Tag(sort, date)

Instance: encounter-observations
InstanceOf: ResourceListPage
Title: "Encounter observations"
Description: "Observations recorded in an encounter, embedded in the encounter page."
Usage: #example
* insert PageMeta(encounter-observations, EncounterObservations, Observations)
* type = ResourceListPageTypeCS#content
* insert FiltersArtifact(encounter-observations-context)
* insert ViewArtifact(encounter-observations)
* action[0]
  * title = "Observations"
  * input[0]
    * type = #Observation
    * extension[query].valueExpression
      * language = #application/x-fhir-query
      * expression = "Observation?encounter={{%encounter.id}}"
    * sort[0].path = "date"
    * sort[0].direction = #descending
    * limit = 10

// ── The page ─────────────────────────────────────────────────────────────────

RuleSet: SectionVariable(path, name, language, expression)
* {path}.extension[PageVariable][+].valueExpression.name = "{name}"
* {path}.extension[PageVariable][=].valueExpression.language = #{language}
* {path}.extension[PageVariable][=].valueExpression.expression = "{expression}"

Instance: encounter-page
InstanceOf: ResourceDetailPage
Title: "Encounter page"
Description: "One encounter as a Resource Detail Page."
Usage: #example
* identifier.value = "encounter-page"
* status = #final
* date = "2026-12-05"
* author[0].display = "Beda EMR"
* title = "Encounter page"
* extension[subject].extension[name].valueCoding = $sdc-launchContext#encounter
* extension[subject].extension[type].valueCode = #Encounter
// An x-fhir-query variable gives a Bundle; a FHIRPath variable takes the patient out of it.
// The name patient matches the launch context of the patient conditions card, which gets it.
* extension[variable][0].valueExpression
  * name = "patientSearch"
  * language = #application/x-fhir-query
  * expression = "Patient?_id={{%encounter.subject.reference.split('/').last()}}"
* extension[variable][1].valueExpression
  * name = "patient"
  * language = #text/fhirpath
  * expression = "%patientSearch.entry.resource.first()"

// A hook: records the view, renders nothing
* insert PageSection(section[0], component, Records who opened the encounter.)
* insert SectionComponent(section[0], encounter-view-audit)

// Header: title and an in-progress banner with actions
* section[1].title = "Header"
* insert PageSection(section[1], header, Shown above the tabs on every tab.)
* insert PageSection(section[1].section[0], title, Type of the encounter.)
* insert SectionValue(section[1].section[0], [[(%encounter.type.text | %encounter.type.coding.display).first()]])
* section[1].section[1].title = "In progress"
* insert PageSection(section[1].section[1], banner, The encounter is in progress. Finish it when the visit is over.)
* insert SectionCondition(section[1].section[1], [[%encounter.status = 'in-progress']])
* insert SectionArtifact(section[1].section[1], https://emr-core.beda.software/PlanDefinition/encounter-actions)

// Summary tab: all four areas
* section[2].title = "Summary"
* insert PageSection(section[2], tab, The encounter at a glance.)
* insert SectionPath(section[2], summary)
* insert PageSection(section[2].section[0], area-top, Full width at the top.)
* insert PageSection(section[2].section[0].section[0], component, Type and period and practitioner and reason.)
* insert SectionComponent(section[2].section[0].section[0], encounter-summary)
* insert PageSection(section[2].section[1], area-left, Left column.)
* section[2].section[1].section[0].title = "Active conditions"
* insert PageSection(section[2].section[1].section[0], card, Active conditions of the patient of the encounter.)
* insert SectionArtifact(section[2].section[1].section[0], https://emr-core.beda.software/PlanDefinition/patient-conditions)
* insert PageSection(section[2].section[2], area-right, Right column.)
* section[2].section[2].section[0].title = "Observations"
* insert PageSection(section[2].section[2].section[0], list, Observations of the encounter.)
* insert SectionArtifact(section[2].section[2].section[0], https://emr-core.beda.software/PlanDefinition/encounter-observations)
* insert PageSection(section[2].section[3], area-bottom, Full width at the bottom.)
* insert SectionVariable(section[2].section[3], documents, application/x-fhir-query, [[DocumentReference?encounter={{%encounter.id}}&status=current]])
* insert PageSection(section[2].section[3].section[0], component, Documents of the encounter from the documents variable.)
* insert SectionComponent(section[2].section[3].section[0], encounter-documents)

// Results tab: a component, and a nested route that shows a list
* section[3].title = "Results"
* insert PageSection(section[3], tab, Results of the encounter as a chart.)
* insert SectionPath(section[3], results)
* insert SectionComponent(section[3], encounter-results)
* insert PageSection(section[3].section[0], route, All observations of the encounter as a table.)
* insert SectionPath(section[3].section[0], observations)
* insert SectionArtifact(section[3].section[0], https://emr-core.beda.software/PlanDefinition/encounter-observations)
