// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

CodeSystem: PageElementCS
Id: page-element
Title: "Page Element"
Description: "Elements of a resource detail page: the page itself (Composition.type) and the kinds of its sections (Composition.section.code)."
* insert BedaLicense
* ^caseSensitive = true
* ^experimental = false
* #page "Page" "A resource detail page (Composition.type)."
* #header "Header" "Shown above the tabs on every tab: title, title-right, banners and components."
* #title "Title" "The page title; the Section Value extension computes it."
* #title-right "Title right" "Elements right of the title: text, status and actions."
* #text "Text" "Computed text; the Section Value extension computes it."
* #status "Status" "A colored tag: the Section Value extension computes the code, the Section Artifact is the ValueSet with its label and color."
* #actions "Actions" "Buttons: the Section Artifact is a Resource List Page of type actions."
* #banner "Banner" "An alert above the content: title, section text, an optional condition and optional actions (Section Artifact)."
* #tab "Tab" "A tab: title and route path (Section Path). Its content is a list (Section Artifact), a component, or areas and routes in subsections."
* #area-top "Top area" "Full-width area at the top of a tab."
* #area-left "Left area" "Left column of a tab."
* #area-right "Right area" "Right column of a tab."
* #area-bottom "Bottom area" "Full-width area at the bottom of a tab."
* #card "Card" "A dashboard card: the Section Artifact is a Resource List Page of type card."
* #list "List" "An embedded list: the Section Artifact is a Resource List Page of type content."
* #component "Component" "A component of the renderer (Component extension): a widget, or a hook that renders nothing, such as an audit of the page view."
* #route "Route" "A nested route of a tab (Section Path, for example :encounterId), shown instead of the tab content: a component or a list."

ValueSet: PageSectionVS
Id: page-section
Title: "Page Section Value Set"
Description: "Kinds of the sections of a resource detail page."
* insert BedaLicense
* ^experimental = false
* include codes from system PageElementCS
* exclude PageElementCS#page
