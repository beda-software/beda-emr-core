// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

RuleSet: MenuMeta(title)
* title = "{title}"
* status = #current
* mode = #working
* code = AppElementCS#menu

RuleSet: MenuForRole(role)
* extension[useContext][+].valueUsageContext.code = $usage-context-type#user
* extension[useContext][=].valueUsageContext.valueCodeableConcept = UserRoleCS#{role}

// A menu item that opens a Resource List Page
RuleSet: MenuList(route, label, icon, page)
* entry[+].extension[route].valueString = "{route}"
* entry[=].extension[icon].valueCode = ActionIconCS#{icon}
* entry[=].item.reference = "PlanDefinition/{page}"
* entry[=].item.display = "{label}"

// A menu item that is a component of the renderer, or a placeholder
RuleSet: MenuComponent(route, label, icon, code)
* entry[+].extension[route].valueString = "{route}"
* entry[=].extension[icon].valueCode = ActionIconCS#{icon}
* entry[=].extension[component].valueCode = #{code}
* entry[=].item.display = "{label}"

// A route only (not in the menu) that opens a Resource Detail Page
RuleSet: HiddenDetail(route, page)
* entry[+].flag = AppMenuEntryFlagCS#hidden
* entry[=].extension[route].valueString = "{route}"
* entry[=].item.identifier.system = "https://emr-core.beda.software/resource-detail-page"
* entry[=].item.identifier.value = "{page}"

RuleSet: LabelTranslation(lang, text)
* entry[=].item.display.extension[$translation][+].extension[lang].valueCode = #{lang}
* entry[=].item.display.extension[$translation][=].extension[content].valueString = "{text}"
