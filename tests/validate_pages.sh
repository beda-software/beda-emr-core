#!/usr/bin/env bash
# Validates the resource list page, resource detail page and app menu fixtures in tests/pages against the IG profiles.
#
# Every *-valid*.json fixture must have no errors. Every *-invalid-*.json fixture must have exactly the error its
# name stands for (an invariant id or a short pattern), and no other error. detail-invalid-nested-* fixtures check
# that the section invariants also apply to subsections (Composition.section.section is a content reference).
#
# Needs: validator_cli.jar (tests/download_validator.sh) and SUSHI output (sushi build . or scripts/build-ig.sh).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VALIDATOR="$ROOT/validator_cli.jar"
FIXTURES="$ROOT/tests/pages"
OUTPUT="$(mktemp -t validate-pages.XXXXXX).json"

if [ ! -f "$VALIDATOR" ]; then
  echo "validator_cli.jar not found: run tests/download_validator.sh" >&2
  exit 2
fi
if [ ! -d "$ROOT/fsh-generated/resources" ]; then
  echo "fsh-generated/resources not found: run sushi build . first" >&2
  exit 2
fi
# Validate the differentials as the package ships them (scripts/build-ig.sh)
node "$ROOT/scripts/drop-unrolled-content-reference-types.js" "$ROOT/fsh-generated/resources" > /dev/null

echo "Running validator (packages load once)..."
java -jar "$VALIDATOR" "$FIXTURES"/*.json \
  -version 4.0.1 \
  -ig "$ROOT/fsh-generated/resources" \
  -ig hl7.fhir.uv.sdc#4.0.0 \
  -ig org.sql-on-fhir.ig#2.0.0 \
  -tx n/a \
  -output "$OUTPUT" > /dev/null 2>&1 || true

python3 - "$OUTPUT" <<'EOF'
import json, os, sys

# fixture -> pattern its single expected error must contain (None: no errors expected)
EXPECTED = {
    'page-valid': None,
    'page-valid-actions': None,
    'page-valid-context': None,
    'filters-invalid-launch-context': 'Questionnaire.extension',
    'page-invalid-rlp-1-both': 'rlp-1',
    'page-invalid-rlp-1-none': 'rlp-1',
    'page-invalid-rlp-2': 'rlp-2',
    'page-invalid-rlp-3': 'rlp-3',
    'page-invalid-placement': 'footer',
    'view-valid': None,
    'view-invalid-rlv-1': 'rlv-1',
    'view-invalid-rlv-2': 'rlv-2',
    'detail-valid': None,
    'detail-invalid-rdp-1': 'rdp-1',
    'detail-invalid-rdp-2': 'rdp-2',
    'detail-invalid-rdp-3': 'rdp-3',
    'detail-invalid-rdp-4': 'rdp-4',
    'detail-invalid-rdp-5': 'rdp-5',
    'detail-invalid-subject': 'Composition.subject',
    'detail-invalid-nested-rdp-2': 'rdp-2',
    'menu-valid': None,
    'menu-invalid-am-1': 'am-1',
    'menu-invalid-am-2': 'am-2',
    'menu-invalid-am-3': 'am-3',
    'menu-invalid-am-4': 'am-4',
}

def errors(outcome):
    out = []
    for issue in outcome.get('issue', []):
        if issue['severity'] in ('error', 'fatal'):
            text = issue.get('details', {}).get('text', '')
            where = ', '.join(issue.get('expression', []))
            out.append(f'{where}: {text}' if where else text)
    return out

results = {}
for entry in json.load(open(sys.argv[1])).get('entry', []):
    outcome = entry['resource']
    files = [e['valueString'] for e in outcome.get('extension', []) if e['url'].endswith('operationoutcome-file')]
    if files:
        results[os.path.basename(files[0])[:-len('.json')]] = errors(outcome)

passed = failed = 0
for name, pattern in EXPECTED.items():
    errs = results.get(name)
    if errs is None:
        ok, why = False, 'no validation result'
    elif pattern is None:
        ok, why = not errs, 'unexpected errors'
    else:
        matching = [e for e in errs if pattern in e]
        others = [e for e in errs if pattern not in e]
        ok = bool(matching) and not others
        why = f'expected only an error with "{pattern}"'
    print(f"  {'PASS' if ok else 'FAIL'} [{name}]" + ('' if ok else f' - {why}'))
    if not ok:
        for e in errs or []:
            print(f'         {e[:220]}')
    passed += ok
    failed += not ok

missing = set(n for n in results) - set(EXPECTED)
for name in sorted(missing):
    print(f'  WARN [{name}] fixture has no expectation in validate_pages.sh')

print(f'\n{passed} passed, {failed} failed')
sys.exit(1 if failed else 0)
EOF
