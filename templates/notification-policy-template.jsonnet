local policyUtils = import '../lib/notification-policy-utils.libsonnet';

{
  // cfg: map keyed by env:
  // {
  //   stage: {
  //     defaults: { name: 'Stage Alerts' },
  //     byLabel: [
  //       { name: 'Stage Payments Alerts', matchers: [['team','=','payments']] },
  //       { name: 'Stage Critical Alerts',  matchers: [['severity','=','critical']] },
  //     ]
  //   },
  //   prod: { ... }
  // }
  createPolicyFromConfig(environments, cfg, defaultReceiver)::
    policyUtils.policy.create(
      'global',
      // Fallback contact point when nothing matches a child policy
      defaultReceiver,
      [],
      [
        // One top-level route per env (matches env and sets that env's default receiver)
        {
          receiver: cfg[env].defaults.name,
          object_matchers: [['env', '=', env]],
          routes: [
            // Optional label-specific child routes (more specific matches override the parent)
            {
              receiver: child.name,
              object_matchers: child.matchers,
              routes: null,
            }
            for child in (if std.objectHas(cfg[env], 'byLabel') then cfg[env].byLabel else [])
          ],
        }
        for env in environments
      ],
    ),
}