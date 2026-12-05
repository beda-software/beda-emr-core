// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

RuleSet: PageMeta(id, name, title)
* url = "https://emr-core.beda.software/PlanDefinition/{id}"
* name = "{name}"
* title = "{title}"
* status = #active
* insert BedaLicenseInstance

RuleSet: ForRole(role)
* useContext[+].code = $usage-context-type#user
* useContext[=].valueCodeableConcept = UserRoleCS#{role}

RuleSet: FiltersArtifact(id)
* relatedArtifact[filters].label = "filters"
* relatedArtifact[filters].type = #depends-on
* relatedArtifact[filters].resource = "https://emr-core.beda.software/Questionnaire/{id}"

RuleSet: ViewArtifact(id)
* relatedArtifact[view].label = "view"
* relatedArtifact[view].type = #depends-on
* relatedArtifact[view].resource = "https://emr-core.beda.software/ViewDefinition/{id}"

RuleSet: ReportArtifact(id)
* relatedArtifact[report].label = "report"
* relatedArtifact[report].type = #depends-on
* relatedArtifact[report].resource = "https://emr-core.beda.software/ViewDefinition/{id}"

RuleSet: SortByLastUpdated
* action[0].input[0].sort[0].path = "_lastUpdated"
* action[0].input[0].sort[0].direction = #descending
* action[0].input[0].sort[1].path = "_id"
* action[0].input[0].sort[1].direction = #ascending

RuleSet: FiltersMeta(id, name, title)
* url = "https://emr-core.beda.software/Questionnaire/{id}"
* name = "{name}"
* title = "{title}"
* status = #active
* insert BedaLicenseInstance

RuleSet: LaunchContext(name, type, description)
* extension[launchContext][+].extension[name].valueCoding = {name}
* extension[launchContext][=].extension[type].valueCode = #{type}
* extension[launchContext][=].extension[description].valueString = "{description}"

RuleSet: ViewMeta(id, name, title, resource)
* url = "https://emr-core.beda.software/ViewDefinition/{id}"
* name = "{name}"
* title = "{title}"
* status = #active
* insert BedaLicenseInstance
* resource = #{resource}

RuleSet: Column(name, title, path)
* select[0].column[+].name = "{name}"
* select[0].column[=].description = "{title}"
* select[0].column[=].path = "{path}"

RuleSet: Tag(name, value)
* select[0].column[=].tag[+].name = "{name}"
* select[0].column[=].tag[=].value = "{value}"

RuleSet: TitleTranslation(path, lang, text)
* {path}.extension[$translation][+].extension[lang].valueCode = #{lang}
* {path}.extension[$translation][=].extension[content].valueString = "{text}"
