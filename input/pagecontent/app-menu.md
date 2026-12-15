Beda EMR builds its menu and route table in TypeScript, per role. This guide defines them with a FHIR List instead: the [App Menu](StructureDefinition-app-menu.html). With it a client needs no screen code of its own: after sign-in it loads the menu of the user's role and the pages the menu opens, and renders them.

### A menu is a List

An App Menu is a List with `code` [menu](CodeSystem-app-element.html). Its entries are the menu items, in menu order. Each entry has:

| Element | Meaning |
|---|---|
| [Screen Route](StructureDefinition-screen-route.html) | Route pattern, for example `/patients` or `/patients/:id` |
| `item.display` | Menu label, translated with the `translation` extension on `_display` |
| [Action Icon](StructureDefinition-action-icon.html) | Menu icon |
| `flag` [hidden](CodeSystem-app-menu-entry-flag.html) | A route only, not shown in the menu, for example the detail page of a list |
| Target, exactly one of: | |
| `item.reference` | `PlanDefinition/{id}`: a [Resource List Page](StructureDefinition-resource-list-page.html) of type `page` |
| `item.identifier` | A [Resource Detail Page](StructureDefinition-resource-detail-page.html) by its identifier: Composition has no canonical URL in R4 |
| [Component](StructureDefinition-component.html) | A screen the renderer provides, such as a scheduling calendar, or a [placeholder](CodeSystem-component.html) for a screen that is not implemented yet |

### Roles

List has no `useContext` in FHIR R4, so [Menu Use Context](StructureDefinition-menu-use-context.html) carries the role the same way Resource List Pages do: code `usage-context-type#user` and the role as `valueCodeableConcept`. A menu with several of them serves several roles.

A client searches `List?code=https://emr-core.beda.software/CodeSystem/app-element|menu` and keeps the menus of the user's role. The extension is not a search parameter on common servers, and there are few menus, so filtering on the client is enough. When several menus match, their entries are joined in order.

### Loading the screens

The menu is the root of everything a role sees. A client collects the definitions it needs by following references until nothing new turns up:

1. Menu entries: list pages by id, detail pages by identifier.
2. List pages: the filter Questionnaire, the view and the report (`relatedArtifact`), the Questionnaires their actions open (`definitionCanonical`).
3. Views: ValueSets of status columns (`valueSet` tag).
4. Detail pages: the lists, cards, actions and ValueSets of their sections (Section Artifact), recursively.

Each step searches every resource type once with all the canonical URLs (`url=a,b,c`) or identifiers it collected. The result can be kept as one Bundle for the session.

### Routes

- The first segment of the route marks the active menu item, so `/patients/:id` keeps Patients highlighted.
- A detail page route has exactly one parameter, the id of the page subject. The renderer appends `/*` for the tabs of the page: `/patients/:id/encounters`.
- The first menu entry that is not hidden is the start page.
