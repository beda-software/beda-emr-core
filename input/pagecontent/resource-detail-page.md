Beda EMR shows one resource, such as a patient, with the `ResourceDetailPage` uber component and, for the patient chart, the patient dashboard. This guide defines those pages with a FHIR Composition instead of TypeScript.

### Artifacts of a page

A detail page is a Composition with the [Resource Detail Page](StructureDefinition-resource-detail-page.html) profile. It arranges other definitions and does not repeat them:

| Element of the page | Defined by |
|---|---|
| Layout: header, tabs, areas, which widget goes where | Composition sections |
| Embedded lists, dashboard cards, header buttons | [Resource List Page](StructureDefinition-resource-list-page.html) PlanDefinitions of type `content`, `card` and `actions` |
| Status tags | ValueSets with labels and [colors](StructureDefinition-display-color.html) |
| Forms | Questionnaires, opened by actions |
| Widgets that FHIR does not describe | [Components](StructureDefinition-component.html) of the renderer |

The Composition is a definition of a page, not a document about a subject. It has no `subject`; [Page Subject](StructureDefinition-page-subject.html) names the resource the page shows. `type` is always [page](CodeSystem-page-element.html), which tells page definitions apart from clinical Compositions such as notes: a server that stores both must exclude this type from clinical Composition searches. Composition has no canonical URL in FHIR R4, so a page is identified by `identifier` (system `https://emr-core.beda.software/resource-detail-page`).

### Subject and variables

The renderer reads `{type}/{id}` with the id from the route and makes the resource available as `%resource` and under the name of [Page Subject](StructureDefinition-page-subject.html), for example `%patient`.

[Page Variable](StructureDefinition-page-variable.html) computes further values for the whole page or for a section and its subsections, like the SDC `variable` extension of a Questionnaire: `text/fhirpath` gives a value, `application/x-fhir-query` runs a search and gives its Bundle. Variables are evaluated in order and can use the subject and earlier variables, so a search can depend on today's date (`date=ge{{today()}}`), which a GraphDefinition can not.

Embedded lists, cards and actions get the subject and every variable whose name matches one of their [List Contexts](StructureDefinition-list-context.html), and pass them on to the Questionnaires their actions open. Expressions can also use `%user`, `%role` and `%practitioner`.

### Sections

A section is one element of the page; its `code` from [Page Element](CodeSystem-page-element.html) is the kind of element:

| Code | Element | Uses |
|---|---|---|
| `header` | Shown above the tabs on every tab | subsections |
| `title` | The page title | Section Value |
| `title-right` | Elements right of the title | subsections |
| `text` | Computed text | Section Value |
| `status` | A colored tag | Section Value (the code), Section Artifact (the ValueSet) |
| `actions` | Buttons | Section Artifact (a Resource List Page of type `actions`) |
| `banner` | An alert above the content | `title`, `text` (the message), optional Section Artifact (actions) |
| `tab` | A tab | `title`, Section Path; content: Section Artifact (a list), Component, or subsections |
| `area-top`, `area-left`, `area-right`, `area-bottom` | Dashboard areas of a tab | subsections |
| `card` | A dashboard card | Section Artifact (a Resource List Page of type `card`) |
| `list` | An embedded list | Section Artifact (a Resource List Page of type `content`) |
| `component` | A widget, or a hook that renders nothing (for example an audit of who viewed the page) | Component |
| `route` | A nested route of a tab, shown instead of the tab content | Section Path (for example `:encounterId`); Component or Section Artifact |

Every section can have [Section Condition](StructureDefinition-section-condition.html), FHIRPath that hides it unless true: a banner for an archived patient, a tab for some roles only. The first tab is also shown when the route names no tab.

Each section has a `text` saying what it is for: FHIR requires a section to have text, entries or subsections. For a banner the text is the message. Sections have no `entry`; definitions are linked with [Section Artifact](StructureDefinition-section-artifact.html) by canonical URL.

Titles are translated with the standard translation extension on `section.title`.

The profile's invariants are on `Composition.section`. Subsections are a content reference to the same element, and the HL7 validator applies the invariants to them too (checked by `tests/validate_pages.sh`).

### Example

The [patient chart](Composition-patient-chart.html):

* the header has the patient name, the next booked appointment (a page variable that searches for it), a status tag from [Record Status](ValueSet-record-status.html) and the [patient chart actions](PlanDefinition-patient-chart-actions.html); a banner shows when the patient is archived;
* the Overview tab has a general information component on the left and the [active conditions](PlanDefinition-patient-conditions.html) card on the right;
* the Encounters tab embeds the [patient encounters](PlanDefinition-patient-encounters.html) list, with one encounter as a nested route;
* the Documents tab is a component that patients do not see.

The [encounter page](Composition-encounter-page.html) shows the rest:

* page variables: an `x-fhir-query` variable finds the patient of the encounter and a FHIRPath variable named `patient` takes it from the Bundle. The [active conditions](PlanDefinition-patient-conditions.html) card declares a `patient` List Context, so it gets that patient, the same card as on the patient chart;
* a section variable: the bottom area searches the documents of the encounter for the component in it;
* a hook component that records the view and renders nothing;
* a banner with the [encounter actions](PlanDefinition-encounter-actions.html);
* all four areas, an [observations](PlanDefinition-encounter-observations.html) list in the right area, and a nested route that shows the same list.
