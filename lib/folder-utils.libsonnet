{
  folder: {
    new(name, spec={})::
      {
        apiVersion: 'grizzly.grafana.com/v1alpha1',
        kind: 'DashboardFolder',
        metadata: {
          name: name,
        },
        spec: spec,
      },
  },
}