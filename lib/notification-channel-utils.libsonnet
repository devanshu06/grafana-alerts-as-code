{
  contactPoint: {
    create(name, uid, type, settings)::
      {
        'AlertContactPoint+': {
          [uid]: {
            apiVersion: 'grizzly.grafana.com/v1alpha1',
            kind: 'AlertContactPoint',
            metadata: { name: uid },
            spec: {
              name: name,
              disableResolveMessage: false,
              uid: uid,
              type: type,
              settings: settings,
            },
          },
        },
      },

    // NEW: build one contact point with multiple integrations
    // integrations is an object like:
    // { slack: {url: ...}, pagerduty: {integrationKey: ...}, webhook: {...} }
    createMany(name, uidPrefix, integrations)::
      local types = std.objectFields(integrations);
      local mergeAll(arr) = std.foldl(function(acc, x) std.mergePatch(acc, x), arr, {});
      mergeAll([
        self.create(
          name,
          uidPrefix + '-' + t,
          t,
          integrations[t]
        )
        for t in types
      ]),
  },
}