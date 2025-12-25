// lib/alert-utils.libsonnet
local defaultModel(x) = x {
  intervalMs: 1000,
  maxDataPoints: 43200,
};

local buildRule(name,
                uid,
                title,
                folderUid,
                intervalSec,
                forDur,
                labels,
                annotations,
                reducer,
                reduceSettings,
                evaluator,
                datasourceUid,
                queryModel) = {

  apiVersion: "grizzly.grafana.com/v1alpha1",
  kind: "AlertRuleGroup",
  metadata: { name: folderUid + "." + name },

  spec: {
    folderUid: folderUid,
    interval: intervalSec,
    title: name,

    rules: [{
      uid: uid,
      title: title,
      folderUID: folderUid,
      ruleGroup: name,
      condition: "C",
      "for": forDur,
      labels: labels,
      orgID: 1,
      annotations: annotations,
      noDataState: "OK",
      execErrState: "Alerting",

      data: [
        // — A ­­­—————————————————————————————————————————————— builder / raw SQL
        {
          refId: "A",
          relativeTimeRange: { from: 300 },
          datasourceUid: datasourceUid,
          model: defaultModel(queryModel) + { refId: "A" },
        },
        // — B — reduce last() —————————————————————————————————————
        {
          refId: "B",
          relativeTimeRange: {},
          datasourceUid: "__expr__",
          model: defaultModel({
            type: "reduce",
            reducer: reducer,
            expression: "A",
            settings: reduceSettings,
          }) + { refId: "B" },
        },
        // — C — threshold evaluator ——————————————————————————————
        {
          refId: "C",
          relativeTimeRange: {},
          datasourceUid: "__expr__",
          model: defaultModel({
            type: "threshold",
            expression: "B",
            conditions: [{
              type: "query",
              evaluator: evaluator,
              operator: { type: "and" },
              query: { params: ["B"] },
              reducer: { type: "last", params: [] },
            }],
          }) + { refId: "C" },
        },
      ],
    }],
  },
};

{ rule+: { buildRule: buildRule } }
