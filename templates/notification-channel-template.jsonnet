local notificationUtils = import '../lib/notification-channel-utils.libsonnet';

{
  // envCfg:
  // {
  //   defaults: { id: 'default', name: '<env> Alerts', integrations: {...} },
  //   byLabel: [
  //     { id: 'payments', name: '<env> Payments Alerts', integrations: {...} },
  //     { id: 'critical', name: '<env> Critical Alerts', integrations: {...} },
  //   ],
  // }
  createContactPointsForEnv(env, envCfg)::
    local mergeAll(arr) = std.foldl(function(acc, x) std.mergePatch(acc, x), arr, {});

    local defaultCP =
      notificationUtils.contactPoint.createMany(
        envCfg.defaults.name,
        env + '-' + envCfg.defaults.id,
        envCfg.defaults.integrations
      );

    local customCPs = [
      notificationUtils.contactPoint.createMany(
        cp.name,
        env + '-' + cp.id,
        cp.integrations
      )
      for cp in (if std.objectHas(envCfg, 'byLabel') then envCfg.byLabel else [])
    ];

    mergeAll([ defaultCP ] + customCPs),
}