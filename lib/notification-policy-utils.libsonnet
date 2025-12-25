{
  policy: {
    create(policyName, receiverName, matchers, routes = [])::
      {
        'AlertNotificationPolicy+': {
          [policyName]: {
            apiVersion: 'grizzly.grafana.com/v1alpha1',
            kind: 'AlertNotificationPolicy',
            metadata: { name: policyName },
            spec: {
              group_by: ['grafana_folder', 'alertname'],
              receiver: receiverName,
              active_time_intervals: null,
              mute_time_intervals: null,
              group_wait: '30s',
              group_interval: '5m',
              repeat_interval: '4h',
              routes: routes,
            } + (if std.length(matchers) > 0 then { object_matchers: matchers } else {}),
          },
        },
      },
  },
}