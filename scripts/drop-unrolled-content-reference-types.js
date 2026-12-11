#!/usr/bin/env node
// Removes the `type` SUSHI writes on an unrolled contentReference element in a profile's differential.
//
// To constrain the children of an element defined by contentReference (PlanDefinition.action.action is
// #PlanDefinition.action), SUSHI unrolls it and writes `type: [{code: BackboneElement}]` in the differential. The type
// is redundant: the snapshot generator unrolls the element without it. With it, Aidbox (fhir-schema) treats the
// element as a new backbone that knows only the children the differential gives a type, and reports the inherited
// ones (title, description, definitionCanonical, ...) as unknown elements.
//
// Runs on SUSHI output, before the IG Publisher: node scripts/drop-unrolled-content-reference-types.js [dir]

const fs = require('fs');
const os = require('os');
const path = require('path');

const dir = process.argv[2] ?? 'fsh-generated/resources';
const core = path.join(process.env.FHIR_PACKAGE_CACHE ?? path.join(os.homedir(), '.fhir', 'packages'),
    'hl7.fhir.r4.core#4.0.1', 'package');

const contentReferences = new Map();
function contentReferencePaths(type) {
    if (!contentReferences.has(type)) {
        const file = path.join(core, `StructureDefinition-${type}.json`);
        const sd = fs.existsSync(file) ? JSON.parse(fs.readFileSync(file, 'utf8')) : undefined;
        contentReferences.set(type, new Set((sd?.snapshot?.element ?? [])
            .filter((e) => e.contentReference).map((e) => e.path)));
    }
    return contentReferences.get(type);
}

let changed = 0;
for (const name of fs.readdirSync(dir).filter((f) => f.startsWith('StructureDefinition-') && f.endsWith('.json'))) {
    const file = path.join(dir, name);
    const sd = JSON.parse(fs.readFileSync(file, 'utf8'));
    if (sd.derivation !== 'constraint' || sd.kind !== 'resource') continue;
    const unrolled = contentReferencePaths(sd.type);
    let edited = false;
    for (const element of sd.differential?.element ?? []) {
        const backbone = element.type?.length === 1 && element.type[0].code === 'BackboneElement'
            && Object.keys(element.type[0]).length === 1;
        if (backbone && unrolled.has(element.path)) {
            delete element.type;
            edited = true;
            console.log(`${name}: dropped the type of unrolled ${element.id}`);
        }
    }
    if (edited) {
        fs.writeFileSync(file, JSON.stringify(sd, null, 2) + '\n');
        changed++;
    }
}
if (contentReferences.size && [...contentReferences.values()].every((s) => s.size === 0)) {
    console.error(`hl7.fhir.r4.core#4.0.1 not found in ${core}: run sushi first`);
    process.exit(1);
}
console.log(`${changed} profile(s) changed`);
