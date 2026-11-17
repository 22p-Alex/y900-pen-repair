#!/usr/bin/env python3
"""Unexpected errors or missing expected red tests cannot masquerade as mutation success."""
import json
import sys
from pathlib import Path
root=Path(sys.argv[1])
def read(name):
    data=json.loads((root/(name+'-summary.json')).read_text())
    assert data['errors']==0, (name, 'unexpected runtime/setup errors', data)
    return data
reference=read('reference')
assert reference['failed']==0 and reference['passed']>0, reference
current=read('current-defects')
assert set(current['failed_properties'])=={'P1','P2','P3','P5'}, current
expected={
    'mutation-identity-first':('P1','P1.subscriptions_before_identity_success'),
    'mutation-missing-retries':('P2','P2.retry_on_name'),
    'mutation-duplicate-subscriptions':('P2','P2.success_no_duplicate_subscriptions_or_hooks'),
    'mutation-drop-request':('P3','P3.dock_then_identity_latched_once'),
    'mutation-keep-on-undock':('P3','P3.undock_revokes_request'),
    'mutation-ignore-expiry':('P3','P3.expiry_revokes_request'),
    'mutation-repeat-shown':('P3','P3.display_consumes_request_no_repeats'),
    'mutation-accept-stale':('P4','P4.card_revision_respects_task_kind'),
    'mutation-require-tx':('P3','P3.tx_is_data_not_display_permission'),
    'mutation-failure-no-state':('P5','P5.identity_failure_has_structured_state'),
    'mutation-recreate-log':('P5','P5.long_log_preserves_failure_evidence'),
    'mutation-skip-priming':('P6','P6.fully_ready_startup_snapshot_no_popup'),
}
rows=[]
for name,(prop,required_case) in expected.items():
    summary=read(name)
    assert summary['failed']>0 and set(summary['failed_properties'])=={prop}, (name, summary)
    assert required_case in summary['failed_cases'], (name, required_case, summary)
    rows.append((name,summary))
print('VERIFIED reference: %d cases, %d assertions, all green' % (reference['passed'],reference['assertions']))
print('VERIFIED current-defects: %d expected red cases; properties=%s' % (current['failed'],','.join(current['failed_properties'])))
for name,summary in rows:
    print('VERIFIED %s: %d expected assertion failures (%s)' % (name,summary['failed'],','.join(summary['failed_properties'])))
print('PASS harness credibility: all six properties have independent failing negative controls; no runtime/setup errors')
