// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

RuleSet: PageSection(path, code, text)
* {path}.code = PageElementCS#{code}
* {path}.text.status = #additional
* {path}.text.div = "<div xmlns=\"http://www.w3.org/1999/xhtml\">{text}</div>"

RuleSet: SectionValue(path, expression)
* {path}.extension[SectionValue].valueExpression.language = #text/fhirpath
* {path}.extension[SectionValue].valueExpression.expression = "{expression}"

RuleSet: SectionCondition(path, expression)
* {path}.extension[SectionCondition].valueExpression.language = #text/fhirpath
* {path}.extension[SectionCondition].valueExpression.expression = "{expression}"

RuleSet: SectionArtifact(path, url)
* {path}.extension[SectionArtifact].valueCanonical = "{url}"

RuleSet: SectionPath(path, value)
* {path}.extension[SectionPath].valueString = "{value}"

RuleSet: SectionComponent(path, code)
* {path}.extension[Component].valueCode = ExampleComponentCS#{code}
